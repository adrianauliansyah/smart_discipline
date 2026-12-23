import { before, after, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, collection, query, where, getDocFromServer, getDocsFromServer, setDoc, updateDoc, deleteDoc, serverTimestamp, Timestamp } from 'firebase/firestore';
let env;
const projectId = 'demo-smart-discipline';
const client = (uid, verified = true) => env.authenticatedContext(uid, {email: `${uid}@example.com`, email_verified: verified}).firestore();
const ref = (db, c, id) => doc(db, c, id);
const q = (db,c,k,v) => query(collection(db,c),where(k,'==',v));
const audit = uid => ({updatedBy:uid,updatedAt:serverTimestamp()});
const date = Timestamp.fromDate(new Date('2026-01-05T00:00:00Z'));
const id = 's1~20260105~bolos';
const asAdmin = () => client('admin');
const report = (uid='teacher', extra={}) => ({studentUid:'s1',studentName:'s1',classId:'c1',className:'XI A',day:date,category:'bolos',description:'Laporan contoh',points:10,status:'proses',createdBy:uid,createdAt:serverTimestamp(),...audit(uid),...extra});
const vr = (db, rid=id) => ref(db,'violations',rid);
const make = (db,uid='teacher',extra={},rid=id) => setDoc(vr(db,rid),report(uid,extra));
const change = (db,uid='teacher',extra={},rid=id) => updateDoc(vr(db,rid),{...extra,...audit(uid)});
const seed = async () => assertSucceeds(make(client('teacher')));
const score = async (db=asAdmin(),uid='s1') => {
  const rows=await getDocsFromServer(q(db,'violations','studentUid',uid));
  return Math.max(0,100-rows.docs.reduce((sum,r)=>sum+(r.data().status==='selesai'?r.data().points:0),0));
};
before(async () => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8085','Only run against local emulator.');
  env = await initializeTestEnvironment({projectId,firestore:{host:'127.0.0.1',port:8085,rules:readFileSync(new URL('./firestore.rules',import.meta.url),'utf8')}});
});
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async ctx => {
    const db=ctx.firestore();
    for(const [uid,role,isActive] of [['admin','admin',true],['teacher','guru',true],['subject','guru',true],['outside','guru',true],['inactive','guru',false],['s1','siswa',true],['s2','siswa',true],['s3','siswa',false],['p1','orangtua',true],['p2','orangtua',true],['p3','orangtua',false],['pending','pending',false]]) {
      await setDoc(ref(db,'users',uid),{name:uid,email:`${uid}@example.com`,role,isActive});
    }
    for(const [classId,name,homeroomTeacherUid] of [['c1','XI A','teacher'],['c2','XI B','outside']]) await setDoc(ref(db,'classes',classId),{name,schoolYear:'2026/2027',homeroomTeacherUid,...audit('admin')});
    for(const [uid,classId] of [['s1','c1'],['s2','c2'],['s3','c1']]) await setDoc(ref(db,'students',uid),{nis:uid,classId,score:100,...audit('admin')});
    await setDoc(ref(db,'class_teacher_links','c1~subject'),{classId:'c1',teacherUid:'subject',...audit('admin')});
    await setDoc(ref(db,'class_teacher_links','c1~inactive'),{classId:'c1',teacherUid:'inactive',...audit('admin')});
    for(const parentUid of ['p1','p3']) await setDoc(ref(db,'student_parent_links',`s1~${parentUid}`),{studentUid:'s1',parentUid,relationship:'wali',...audit('admin')});
  });
});
after(async()=>{if(env) await env.cleanup();});
test('V01 ALLOW homeroom creates pending report; score remains 100',async()=>{await seed();assert.equal((await getDocFromServer(vr(asAdmin()))).data().status,'proses');assert.equal(await score(),100);});
test('V02 ALLOW assigned teacher reports other category',async()=>assertSucceeds(make(client('subject'),'subject',{category:'terlambat'},'s1~20260105~terlambat')));
test('V03 DENY unrelated teacher or wrong student class',async()=>{await assertFails(make(client('outside'),'outside'));await assertFails(make(client('teacher'),'teacher',{studentUid:'s2',studentName:'s2',classId:'c2',className:'XI B'},'s2~20260105~bolos'));});
test('V04 DENY admin, student, parent, anonymous and pending writes',async()=>{for(const uid of ['admin','s1','p1','pending'])await assertFails(make(client(uid),uid));await assertFails(make(env.unauthenticatedContext().firestore()));});
test('V05 DENY inactive or unverified teacher and inactive student',async()=>{await assertFails(make(client('inactive'),'inactive'));await assertFails(make(client('teacher',false)));await assertFails(make(client('teacher'),'teacher',{studentUid:'s3',studentName:'s3'},'s3~20260105~bolos'));});
test('V06 DENY completed or cancelled initial report',async()=>{for(const status of ['selesai','batal'])await assertFails(make(client('teacher'),'teacher',{status}));});
test('V07 DENY invalid category, empty description or invalid points',async()=>{for(const extra of [{category:'invalid'},{description:''},{description:'x'.repeat(501)},{points:0},{points:-5},{points:101},{points:1.5},{points:'10'}])await assertFails(make(client('teacher'),'teacher',extra));});
test('V08 DENY alternate ID and duplicate creation',async()=>{await seed();await assertFails(make(client('teacher'),'teacher',{},'duplicate'));await assertFails(make(client('teacher')));assert.equal((await getDocsFromServer(collection(asAdmin(),'violations'))).size,1);});
test('V09 DENY future date, wrong time and dates before 2000',async()=>{for(const [day,rid] of [['2099-01-01T00:00:00Z','s1~20990101~bolos'],['2026-01-05T01:00:00Z',id],['1999-01-01T00:00:00Z','s1~19990101~bolos']])await assertFails(make(client('teacher'),'teacher',{day:Timestamp.fromDate(new Date(day))},rid));});
test('V10 DENY forged identity, class and audit fields or extra data',async()=>{for(const extra of [{studentName:'Fake'},{className:'Fake'},{createdBy:'admin'},{updatedBy:'admin'},{createdAt:date},{updatedAt:date},{score:1}])await assertFails(make(client('teacher'),'teacher',extra));});
test('V11 ALLOW completion once; repeated completion does not reduce again',async()=>{await seed();const db=client('teacher');await assertSucceeds(change(db,'teacher',{status:'selesai'}));assert.equal(await score(),90);await assertSucceeds(change(db,'teacher',{status:'selesai'}));assert.equal(await score(),90);assert.equal((await getDocFromServer(ref(asAdmin(),'students','s1'))).data().score,100);});
test('V12 ALLOW point correction, cancellation, reopening and completion',async()=>{await seed();const db=client('teacher');await assertSucceeds(change(db,'teacher',{status:'selesai',points:20}));assert.equal(await score(),80);await assertSucceeds(change(db,'teacher',{points:5}));assert.equal(await score(),95);await assertSucceeds(change(db,'teacher',{status:'batal'}));assert.equal(await score(),100);await assertSucceeds(change(db,'teacher',{status:'proses'}));assert.equal(await score(),100);await assertSucceeds(change(db,'teacher',{status:'selesai'}));assert.equal(await score(),95);});
test('V13 ALLOW multiple completed categories, score floor and recovery',async()=>{await seed();const db=client('teacher');const rid='s1~20260105~terlambat';await assertSucceeds(make(db,'teacher',{category:'terlambat',points:70},rid));await assertSucceeds(change(db,'teacher',{status:'selesai',points:60}));await assertSucceeds(change(db,'teacher',{status:'selesai'},rid));assert.equal(await score(),0);await assertSucceeds(change(db,'teacher',{status:'batal'},rid));assert.equal(await score(),40);});
test('V14 DENY immutable report identity and invalid correction',async()=>{await seed();const db=client('teacher');for(const extra of [{studentUid:'s2'},{studentName:'Fake'},{classId:'c2'},{className:'Fake'},{category:'lainnya'},{day:Timestamp.fromDate(new Date('2026-01-06T00:00:00Z'))},{createdBy:'subject'},{createdAt:serverTimestamp()},{status:'fake'},{points:0},{score:1}])await assertFails(change(db,'teacher',extra));});
test('V15 DENY nonteacher corrections and deletion by all roles',async()=>{await seed();for(const uid of ['admin','s1','p1','outside'])await assertFails(change(client(uid),uid,{status:'selesai'}));for(const uid of ['admin','teacher','s1','p1'])await assertFails(deleteDoc(vr(client(uid))));});
test('V16 ALLOW scoped admin and teacher list and per-student score query',async()=>{await seed();assert.equal((await assertSucceeds(getDocsFromServer(collection(asAdmin(),'violations')))).size,1);for(const uid of ['teacher','subject']){const db=client(uid);assert.equal((await assertSucceeds(getDocsFromServer(q(db,'violations','classId','c1')))).size,1);assert.equal(await score(db),100);}});
test('V17 DENY broad and unrelated teacher reads',async()=>{await seed();await assertFails(getDocsFromServer(collection(client('teacher'),'violations')));await assertFails(getDocsFromServer(q(client('outside'),'violations','classId','c1')));await assertFails(getDocsFromServer(q(client('outside'),'violations','studentUid','s1')));});
test('V18 ALLOW own student reads pending report and full history',async()=>{await seed();assert.equal((await assertSucceeds(getDocsFromServer(q(client('s1'),'violations','studentUid','s1')))).size,1);await assertFails(getDocsFromServer(collection(client('s1'),'violations')));await assertFails(getDocFromServer(vr(client('s2'))));});
test('V19 ALLOW linked parent; DENY unrelated inactive and unverified readers',async()=>{await seed();await assertSucceeds(getDocsFromServer(q(client('p1'),'violations','studentUid','s1')));for(const db of [client('p2'),client('p3'),client('p1',false),client('s1',false),env.unauthenticatedContext().firestore()])await assertFails(getDocFromServer(vr(db)));await assertFails(getDocsFromServer(collection(client('p1'),'violations')));});
test('V20 DENY access after unlink, assignment removal and account deactivation',async()=>{await seed();await assertSucceeds(deleteDoc(ref(asAdmin(),'student_parent_links','s1~p1')));await assertFails(getDocFromServer(vr(client('p1'))));await assertSucceeds(deleteDoc(ref(asAdmin(),'class_teacher_links','c1~subject')));await assertFails(change(client('subject'),'subject',{status:'selesai'}));await assertFails(getDocFromServer(vr(client('subject'))));await assertSucceeds(updateDoc(ref(asAdmin(),'users','teacher'),{isActive:false,...audit('admin')}));await assertFails(change(client('teacher'),'teacher',{status:'selesai'}));});
test('V21 ALLOW current teacher full student history after transfer; former teacher cannot edit',async()=>{await seed();await assertSucceeds(change(client('teacher'),'teacher',{status:'selesai'}));await assertSucceeds(updateDoc(ref(asAdmin(),'students','s1'),{classId:'c2',...audit('admin')}));await assertFails(change(client('teacher'),'teacher',{points:20}));assert.equal(await score(client('outside')),90);await assertSucceeds(change(client('outside'),'outside',{points:20}));assert.equal(await score(),80);});
test('V22 DENY raw score changes by teacher and admin',async()=>{await seed();for(const uid of ['admin','teacher','s1'])await assertFails(updateDoc(ref(client(uid),'students','s1'),{score:0,...audit(uid)}));});
test('V23 ALLOW Alfa without automatic violation or deduction',async()=>{await assertSucceeds(setDoc(ref(client('teacher'),'attendance','s1~20260105'),{studentUid:'s1',classId:'c1',className:'XI A',day:date,status:'alfa',...audit('teacher')}));assert.equal((await getDocsFromServer(collection(asAdmin(),'violations'))).size,0);assert.equal(await score(),100);});
test('V24 DENY report creation after student role change and other future modules',async()=>{await assertSucceeds(updateDoc(ref(asAdmin(),'users','s1'),{role:'guru',...audit('admin')}));await assertFails(make(client('teacher')));await assertFails(setDoc(ref(client('s2'),'achievements','x'),{title:'demo'}));});
