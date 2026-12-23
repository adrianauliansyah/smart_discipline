import { before, after, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, collection, query, orderBy, limit, getDocsFromServer, setDoc, updateDoc, serverTimestamp, Timestamp } from 'firebase/firestore';
let env;
const projectId = 'demo-smart-discipline';
const client = (uid, verified = true) => env.authenticatedContext(uid, {email: `${uid}@example.com`, email_verified: verified}).firestore();
const ref = (db, c, id) => doc(db, c, id);
const audit = uid => ({updatedBy:uid,updatedAt:serverTimestamp()});
const date = Timestamp.fromDate(new Date('2026-01-05T00:00:00Z'));
const sources = [['users','createdAt'],['users','updatedAt'],['attendance','updatedAt'],['violations','updatedAt'],['achievements','createdAt'],['students','updatedAt'],['teachers','updatedAt'],['parents','updatedAt'],['classes','updatedAt'],['student_parent_links','updatedAt'],['class_teacher_links','updatedAt']];
const feed = (db,c,field) => getDocsFromServer(query(collection(db,c),orderBy(field,'desc'),limit(20)));
const denyFeed = async db => { for(const [c,field] of sources) await assertFails(feed(db,c,field)); };
before(async () => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8085','Only run against local emulator.');
  env = await initializeTestEnvironment({projectId,firestore:{host:'127.0.0.1',port:8085,rules:readFileSync(new URL('./firestore.rules',import.meta.url),'utf8')}});
});
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async ctx => {
    const db=ctx.firestore();
    for(const [uid,role,isActive] of [['admin','admin',true],['teacher','guru',true],['subject','guru',true],['outside','guru',true],['inactive','guru',false],['s1','siswa',true],['s2','siswa',true],['s3','siswa',false],['p1','orangtua',true],['p2','orangtua',true],['p3','orangtua',false],['pending','pending',false]]) {
      await setDoc(ref(db,'users',uid),{name:uid,email:`${uid}@example.com`,role,isActive,createdAt:date});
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
test('M01 ALLOW active admin all bounded monitoring queries',async()=>{
  for(const [c,field] of sources) await assertSucceeds(feed(client('admin'),c,field));
});
test('M02 DENY teacher school-wide monitoring queries',async()=>{await denyFeed(client('teacher'));});
test('M03 DENY student school-wide monitoring queries',async()=>{await denyFeed(client('s1'));});
test('M04 DENY parent school-wide monitoring queries',async()=>{await denyFeed(client('p1'));});
test('M05 DENY pending and anonymous school-wide monitoring',async()=>{await denyFeed(client('pending'));await denyFeed(env.unauthenticatedContext().firestore());});
test('M06 DENY unverified or inactive admin school-wide monitoring',async()=>{
  await denyFeed(client('admin',false));
  await env.withSecurityRulesDisabled(async ctx=>updateDoc(ref(ctx.firestore(),'users','admin'),{isActive:false}));
  await denyFeed(client('admin'));
});
test('M07 DENY fabricated activity log writes by all roles',async()=>{
  for(const uid of ['admin','teacher','s1','p1','pending']){
    await assertFails(setDoc(ref(client(uid),'activity_logs','fake'),{actorUid:uid,createdAt:serverTimestamp(),action:'fake'}));
  }
});
test('M08 ALLOW monitoring confirmed attendance update without duplication',async()=>{
  const teacher=client('teacher'), admin=client('admin');
  const record=ref(teacher,'attendance','s1~20260105');
  await assertSucceeds(setDoc(record,{studentUid:'s1',classId:'c1',className:'XI A',day:date,status:'hadir',...audit('teacher')}));
  const initial=(await assertSucceeds(feed(admin,'attendance','updatedAt'))).docs[0].data();
  await assertSucceeds(updateDoc(record,{status:'izin',...audit('teacher')}));
  const latest=await assertSucceeds(feed(admin,'attendance','updatedAt'));
  assert.equal(latest.size,1);
  assert.equal(latest.docs[0].data().status,'izin');
  assert.equal(latest.docs[0].data().updatedBy,'teacher');
  assert.ok(latest.docs[0].data().updatedAt.toMillis()>=initial.updatedAt.toMillis());
});
