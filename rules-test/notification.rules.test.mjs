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
const cursor = (db, parent='p1', student='s1') => doc(db,'notification_reads',parent,'children',student);
const mark = (db, parent='p1', student='s1', extra={}) => setDoc(cursor(db,parent,student),{seenThrough:date,updatedAt:serverTimestamp(),...extra});
const seed = () => assertSucceeds(mark(client('p1')));
const next = Timestamp.fromDate(new Date('2026-01-06T00:00:00Z'));
const old = Timestamp.fromDate(new Date('2026-01-04T00:00:00Z'));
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
    await setDoc(ref(db,'parents','p1'),{phone:'081234567890',...audit('admin')});
    await setDoc(ref(db,'class_teacher_links','c1~subject'),{classId:'c1',teacherUid:'subject',...audit('admin')});
    await setDoc(ref(db,'class_teacher_links','c1~inactive'),{classId:'c1',teacherUid:'inactive',...audit('admin')});
    for(const parentUid of ['p1','p3']) await setDoc(ref(db,'student_parent_links',`s1~${parentUid}`),{studentUid:'s1',parentUid,relationship:'wali',...audit('admin')});
  });
});
after(async()=>{if(env) await env.cleanup();});
test('N01 ALLOW linked parent gets missing cursor',async()=>{const doc=await assertSucceeds(getDocFromServer(cursor(client('p1'))));assert.equal(doc.exists(),false);});
test('N02 ALLOW linked parent creates own read cursor',async()=>{await seed();const d=(await getDocFromServer(cursor(client('p1')))).data();assert.equal(d.seenThrough.toMillis(),date.toMillis());});
test('N03 ALLOW advancing or retaining read cursor',async()=>{await seed();await assertSucceeds(mark(client('p1'),'p1','s1',{seenThrough:next}));await assertSucceeds(mark(client('p1'),'p1','s1',{seenThrough:next}));assert.equal((await getDocFromServer(cursor(client('p1')))).data().seenThrough.toMillis(),next.toMillis());});
test('N04 DENY cursor moving backwards',async()=>{await seed();await assertFails(mark(client('p1'),'p1','s1',{seenThrough:old}));});
test('N05 DENY unrelated child cursor read or write',async()=>{await assertFails(getDocFromServer(cursor(client('p1'),'p1','s2')));await assertFails(mark(client('p1'),'p1','s2'));});
test('N06 DENY other guardian identity even if linked to same child',async()=>{await seed();await assertSucceeds(setDoc(ref(asAdmin(),'student_parent_links','s1~p2'),{studentUid:'s1',parentUid:'p2',relationship:'wali',...audit('admin')}));await assertFails(getDocFromServer(cursor(client('p2'))));await assertFails(mark(client('p2')));await assertSucceeds(mark(client('p2'),'p2','s1'));});
test('N07 DENY other roles or anonymous reading or writing cursor',async()=>{await seed();for(const db of [asAdmin(),client('teacher'),client('s1'),client('pending'),env.unauthenticatedContext().firestore()]){await assertFails(getDocFromServer(cursor(db)));await assertFails(mark(db));}});
test('N08 DENY inactive or unverified parent',async()=>{await assertFails(mark(client('p3'),'p3','s1'));await assertFails(getDocFromServer(cursor(client('p3'),'p3','s1')));await assertFails(mark(client('p1',false)));await assertFails(getDocFromServer(cursor(client('p1',false))));});
test('N09 DENY malformed fields and forged notification text',async()=>{const db=client('p1');await assertFails(setDoc(cursor(db),{seenThrough:date}));for(const extra of [{text:'fake'},{studentUid:'s1'},{seenThrough:123},{updatedAt:date}])await assertFails(mark(db,'p1','s1',extra));});
test('N10 DENY future or pre-2000 cursor',async()=>{for(const value of ['2099-01-01T00:00:00Z','1999-01-01T00:00:00Z'])await assertFails(mark(client('p1'),'p1','s1',{seenThrough:Timestamp.fromDate(new Date(value))}));});
test('N11 DENY cursor deletion or listing',async()=>{await seed();await assertFails(deleteDoc(cursor(client('p1'))));await assertFails(deleteDoc(cursor(asAdmin())));await assertFails(getDocsFromServer(collection(client('p1'),'notification_reads','p1','children')));});
test('N12 DENY access after family unlink',async()=>{await seed();await assertSucceeds(deleteDoc(ref(asAdmin(),'student_parent_links','s1~p1')));await assertFails(getDocFromServer(cursor(client('p1'))));await assertFails(mark(client('p1'),'p1','s1',{seenThrough:next}));});
test('N13 DENY after parent deactivation',async()=>{await seed();await assertSucceeds(updateDoc(ref(asAdmin(),'users','p1'),{isActive:false,...audit('admin')}));await assertFails(getDocFromServer(cursor(client('p1'))));await assertFails(mark(client('p1')));});
test('N14 DENY after child deactivation',async()=>{await seed();await assertSucceeds(updateDoc(ref(asAdmin(),'users','s1'),{isActive:false,...audit('admin')}));await assertFails(getDocFromServer(cursor(client('p1'))));await assertFails(mark(client('p1')));});
test('N15 DENY after parent or child role change',async()=>{await seed();await assertSucceeds(updateDoc(ref(asAdmin(),'users','p1'),{role:'guru',...audit('admin')}));await assertFails(mark(client('p1')));await assertSucceeds(updateDoc(ref(asAdmin(),'users','p1'),{role:'orangtua',...audit('admin')}));await assertSucceeds(updateDoc(ref(asAdmin(),'users','s1'),{role:'guru',...audit('admin')}));await assertFails(getDocFromServer(cursor(client('p1'))));});
test('N16 ALLOW admin contacts and link reads for manual reminders',async()=>{const db=asAdmin();assert.equal((await assertSucceeds(getDocFromServer(ref(db,'parents','p1')))).data().phone,'081234567890');await assertSucceeds(getDocsFromServer(collection(db,'parents')));await assertSucceeds(getDocsFromServer(collection(db,'student_parent_links')));});
test('N17 DENY phone reads for teacher, student and parent',async()=>{for(const uid of ['teacher','subject','s1','p1','p2']){await assertFails(getDocFromServer(ref(client(uid),'parents','p1')));await assertFails(getDocsFromServer(collection(client(uid),'parents')));}});
test('N18 ALLOW linked source queries, DENY unrelated child source queries',async()=>{for(const c of ['attendance','violations','achievements']){await assertSucceeds(getDocsFromServer(q(client('p1'),c,'studentUid','s1')));await assertFails(getDocsFromServer(q(client('p1'),c,'studentUid','s2')));}});
test('N19 ALLOW marker without altering score or source records',async()=>{await seed();const db=asAdmin();assert.equal((await getDocFromServer(ref(db,'students','s1'))).data().score,100);for(const c of ['attendance','violations','achievements'])assert.equal((await getDocsFromServer(collection(db,c))).size,0);await assertFails(updateDoc(ref(client('p1'),'students','s1'),{score:90,...audit('p1')}));});
test('N20 DENY forged notification and untrusted WhatsApp delivery logs',async()=>{for(const uid of ['p1','s1','teacher','admin'])for(const c of ['notifications','whatsapp_deliveries','notification_reads'])await assertFails(setDoc(ref(client(uid),c,'fake'),{studentUid:'s1',text:'fake',sent:true}));});
