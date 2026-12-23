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
const asAdmin = () => client('admin');
const ar = (db, id='a1') => ref(db,'achievements',id);
const data = (uid='s1', extra={}) => ({studentUid:uid,title:'Juara lomba informatika',category:'akademik',day:date,source:'mandiri',createdAt:serverTimestamp(),...extra});
const create = (db,uid='s1',extra={},id='a1') => setDoc(ar(db,id),data(uid,extra));
const seed = () => assertSucceeds(create(client('s1')));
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
test('P01 ALLOW active verified student creates own achievement',async()=>{await seed();const d=(await getDocFromServer(ar(asAdmin()))).data();assert.equal(d.source,'mandiri');assert.equal(d.studentUid,'s1');});
test('P02 ALLOW all supported categories and multiple achievements',async()=>{for(const category of ['akademik','olahraga','seni','organisasi','lainnya'])await assertSucceeds(create(client('s1'),'s1',{category},category));assert.equal((await getDocsFromServer(q(client('s1'),'achievements','studentUid','s1'))).size,5);});
test('P03 DENY writing for another student',async()=>assertFails(create(client('s1'),'s2')));
test('P04 DENY other roles and anonymous create',async()=>{for(const uid of ['admin','teacher','p1','pending'])await assertFails(create(client(uid),uid));await assertFails(create(env.unauthenticatedContext().firestore()));});
test('P05 DENY inactive and unverified students',async()=>{await assertFails(create(client('s3'),'s3'));await assertFails(create(client('s1',false)));});
test('P06 DENY missing field, extra points, score or verified flag',async()=>{const missing=data();delete missing.title;await assertFails(setDoc(ar(client('s1')),missing));for(const extra of [{points:10},{score:100},{verified:true}])await assertFails(create(client('s1'),'s1',extra));});
test('P07 DENY invalid title and category',async()=>{for(const extra of [{title:''},{title:'   '},{title:'x'.repeat(121)},{title:1},{category:'unknown'}])await assertFails(create(client('s1'),'s1',extra));});
test('P08 DENY forged source and timestamp',async()=>{for(const extra of [{source:'verified'},{createdAt:date}])await assertFails(create(client('s1'),'s1',extra));});
test('P09 DENY future date, non-midnight and date before 2000',async()=>{for(const value of ['2099-01-01T00:00:00Z','2026-01-05T01:00:00Z','1999-12-31T00:00:00Z'])await assertFails(create(client('s1'),'s1',{day:Timestamp.fromDate(new Date(value))}));});
test('P10 ALLOW student own document and scoped query',async()=>{await seed();await assertSucceeds(getDocFromServer(ar(client('s1'))));assert.equal((await assertSucceeds(getDocsFromServer(q(client('s1'),'achievements','studentUid','s1')))).size,1);});
test('P11 DENY other student and broad list',async()=>{await seed();await assertFails(getDocFromServer(ar(client('s2'))));await assertFails(getDocsFromServer(collection(client('s1'),'achievements')));await assertFails(getDocsFromServer(q(client('s2'),'achievements','studentUid','s1')));});
test('P12 ALLOW linked parent document and scoped query',async()=>{await seed();await assertSucceeds(getDocFromServer(ar(client('p1'))));assert.equal((await assertSucceeds(getDocsFromServer(q(client('p1'),'achievements','studentUid','s1')))).size,1);});
test('P13 DENY unrelated inactive or unverified parent and broad list',async()=>{await seed();for(const db of [client('p2'),client('p3'),client('p1',false)])await assertFails(getDocFromServer(ar(db)));await assertFails(getDocsFromServer(collection(client('p1'),'achievements')));});
test('P14 DENY parent access after unlink',async()=>{await seed();await assertSucceeds(deleteDoc(ref(asAdmin(),'student_parent_links','s1~p1')));await assertFails(getDocFromServer(ar(client('p1'))));await assertFails(getDocsFromServer(q(client('p1'),'achievements','studentUid','s1')));});
test('P15 ALLOW active admin all achievements and school statistics queries',async()=>{await seed();const db=asAdmin();for(const c of ['users','classes','attendance','violations','achievements'])await assertSucceeds(getDocsFromServer(collection(db,c)));assert.equal((await getDocsFromServer(collection(db,'achievements'))).size,1);});
test('P16 DENY teachers, anonymous, pending and inactive admin reads',async()=>{await seed();for(const db of [client('teacher'),client('subject'),client('pending'),env.unauthenticatedContext().firestore()])await assertFails(getDocFromServer(ar(db)));await env.withSecurityRulesDisabled(async ctx=>updateDoc(ref(ctx.firestore(),'users','admin'),{isActive:false}));await assertFails(getDocsFromServer(collection(asAdmin(),'achievements')));});
test('P17 DENY update, overwrite and delete by every role',async()=>{await seed();for(const uid of ['s1','p1','teacher','admin']){await assertFails(updateDoc(ar(client(uid)),{title:'Changed'}));await assertFails(deleteDoc(ar(client(uid))));}await assertFails(create(client('s1')));});
test('P18 DENY access and creation after role change or deactivation',async()=>{await seed();await assertSucceeds(updateDoc(ref(asAdmin(),'users','s1'),{isActive:false,...audit('admin')}));await assertFails(getDocFromServer(ar(client('s1'))));await assertFails(getDocFromServer(ar(client('p1'))));await assertFails(create(client('s1'),'s1',{},'a2'));await assertSucceeds(updateDoc(ref(asAdmin(),'users','s1'),{role:'guru',isActive:true,...audit('admin')}));await assertFails(create(client('s1'),'s1',{},'a2'));await assertFails(getDocFromServer(ar(client('s1'))));});
test('P19 ALLOW achievement without changing score or other collections',async()=>{await seed();const db=asAdmin();assert.equal((await getDocFromServer(ref(db,'students','s1'))).data().score,100);assert.equal((await getDocsFromServer(collection(db,'violations'))).size,0);assert.equal((await getDocsFromServer(collection(db,'attendance'))).size,0);await assertFails(updateDoc(ref(client('s1'),'students','s1'),{score:90,...audit('s1')}));});
test('P20 DENY achievement writer modifying attendance or violations or forged notifications',async()=>{await seed();const db=client('s1');for(const c of ['attendance','violations','notifications'])await assertFails(setDoc(ref(db,c,'fake'),{studentUid:'s1',status:'selesai',points:10}));});
