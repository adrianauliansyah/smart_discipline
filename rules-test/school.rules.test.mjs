import { before, after, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, collection, getDocFromServer, getDocsFromServer, setDoc, updateDoc, deleteDoc, serverTimestamp, writeBatch } from 'firebase/firestore';
let env;
const projectId = 'demo-smart-discipline';
const client = (uid, verified = true) => env.authenticatedContext(uid, {email: `${uid}@example.com`, email_verified: verified}).firestore();
const ref = (db, c, id) => doc(db, c, id);
const audit = (uid = 'admin') => ({updatedBy: uid, updatedAt: serverTimestamp()});
const student = (overrides = {}) => ({nis:'001', classId:'class1', score:100, ...audit(), ...overrides});
const klass = (overrides = {}) => ({name:'XI RPL 1',schoolYear:'2026/2027',homeroomTeacherUid:'teacher',...audit(),...overrides});
const family = (overrides = {}) => ({studentUid:'student',parentUid:'parent',relationship:'ibu',...audit(),...overrides});
const assignment = (overrides = {}) => ({classId:'class1',teacherUid:'teacher',...audit(),...overrides});
before(async () => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, '127.0.0.1:8085', 'Only run against local emulator.');
  env = await initializeTestEnvironment({projectId, firestore:{host:'127.0.0.1',port:8085,rules:readFileSync(new URL('./firestore.rules',import.meta.url),'utf8')}});
});
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async ctx => {
    const db = ctx.firestore();
    for (const [uid,role,isActive] of [['admin','admin',true],['inactive-admin','admin',false],['student','siswa',true],['student2','siswa',true],['teacher','guru',true],['parent','orangtua',true],['parent2','orangtua',true],['inactive-parent','orangtua',false],['pending','pending',false]]) {
      await setDoc(ref(db,'users',uid),{name:uid,email:`${uid}@example.com`,role,isActive});
    }
    await setDoc(ref(db,'classes','class1'),klass());
    await setDoc(ref(db,'students','student'),student());
    await setDoc(ref(db,'teachers','teacher'),{nip:'123',subject:'Informatika',...audit()});
    await setDoc(ref(db,'parents','parent'),{phone:'',...audit()});
  });
});
after(async () => { if(env) await env.cleanup(); });
test('S01 ALLOW admin lists all school collections',async()=>{const db=client('admin');for(const c of ['students','teachers','parents','classes','student_parent_links','class_teacher_links']) await assertSucceeds(getDocsFromServer(collection(db,c)));});
test('S02 ALLOW approval and school profile in one batch',async()=>{const db=client('admin');const b=writeBatch(db);b.update(ref(db,'users','pending'),{role:'siswa',isActive:true,...audit()});b.set(ref(db,'students','pending'),student({nis:'',classId:''}));await assertSucceeds(b.commit());assert.equal((await getDocFromServer(ref(db,'students','pending'))).data().score,100);});
test('S03 ALLOW admin creates legacy profile and edits NIS/class',async()=>{const db=client('admin');await assertSucceeds(setDoc(ref(db,'students','student2'),student({nis:''})));await assertSucceeds(updateDoc(ref(db,'students','student2'),{nis:'002',...audit()}));assert.equal((await getDocFromServer(ref(db,'students','student2'))).data().nis,'002');});
test('S04 DENY profile for wrong role',async()=>assertFails(setDoc(ref(client('admin'),'students','teacher'),student())));
test('S05 DENY starting score other than 100',async()=>assertFails(setDoc(ref(client('admin'),'students','student2'),student({score:99}))));
test('S06 DENY direct score change even by admin',async()=>assertFails(updateDoc(ref(client('admin'),'students','student'),{score:90,...audit()})));
test('S07 DENY nonadmin school writes',async()=>{for(const uid of ['student','teacher','parent','inactive-admin']) await assertFails(updateDoc(ref(client(uid),'students','student'),{nis:'fake',...audit(uid)}));});
test('S08 DENY nonadmin and anonymous school reads',async()=>{for(const db of [client('student'),client('teacher'),client('parent'),client('inactive-admin'),client('admin',false),env.unauthenticatedContext().firestore()]) for(const c of ['students','teachers','parents','classes','student_parent_links','class_teacher_links']) await assertFails(getDocsFromServer(collection(db,c)));});
test('S09 ALLOW admin creates class and edits teacher profile',async()=>{const db=client('admin');await assertSucceeds(setDoc(ref(db,'classes','class2'),klass()));await assertSucceeds(updateDoc(ref(db,'teachers','teacher'),{subject:'Matematika',...audit()}));await assertSucceeds(updateDoc(ref(db,'parents','parent'),{phone:'081234000000',...audit()}));});
test('S10 DENY class with nonteacher homeroom',async()=>assertFails(setDoc(ref(client('admin'),'classes','class2'),klass({homeroomTeacherUid:'student'}))));
test('S11 DENY nonexistent class in student profile',async()=>assertFails(updateDoc(ref(client('admin'),'students','student'),{classId:'missing',...audit()})));
test('S12 ALLOW family links, two guardians, and unlink',async()=>{const db=client('admin');const a=ref(db,'student_parent_links','student~parent');await assertSucceeds(setDoc(a,family()));await assertSucceeds(setDoc(ref(db,'student_parent_links','student~parent2'),family({parentUid:'parent2',relationship:'ayah'})));await assertSucceeds(deleteDoc(a));});
test('S13 DENY student linking own parent',async()=>assertFails(setDoc(ref(client('student'),'student_parent_links','student~parent'),family({updatedBy:'student'}))));
test('S14 DENY invalid family roles or inactive account',async()=>{const db=client('admin');await assertFails(setDoc(ref(db,'student_parent_links','student~teacher'),family({parentUid:'teacher'})));await assertFails(setDoc(ref(db,'student_parent_links','student~inactive-parent'),family({parentUid:'inactive-parent'})));});
test('S15 DENY duplicate link with a different document ID',async()=>assertFails(setDoc(ref(client('admin'),'student_parent_links','duplicate'),family())));
test('S16 ALLOW class teaching assignment and unlink',async()=>{const db=client('admin');const r=ref(db,'class_teacher_links','class1~teacher');await assertSucceeds(setDoc(r,assignment()));await assertSucceeds(deleteDoc(r));});
test('S17 DENY assignment of wrong role',async()=>assertFails(setDoc(ref(client('admin'),'class_teacher_links','class1~student'),assignment({teacherUid:'student'}))));
test('S18 DENY school master deletion and malformed violation write',async()=>{const db=client('admin');await assertFails(deleteDoc(ref(db,'classes','class1')));await assertFails(deleteDoc(ref(db,'students','student')));await assertFails(setDoc(ref(db,'violations','x'),{points:10}));});
test('S19 DENY spoofed audit fields and extra data',async()=>{const db=client('admin');await assertFails(updateDoc(ref(db,'students','student'),{nis:'111',...audit('teacher')}));await assertFails(updateDoc(ref(db,'students','student'),{unknown:true,...audit()}));});
test('S20 ALLOW automatic teacher and parent profiles on role assignment',async()=>{const db=client('admin');for(const [uid,role,c,p] of [['pending','guru','teachers',{nip:'',subject:''}],['student2','orangtua','parents',{phone:''}]]){const b=writeBatch(db);b.update(ref(db,'users',uid),{role,isActive:true,...audit()});b.set(ref(db,c,uid),{...p,...audit()});await assertSucceeds(b.commit());assert.equal((await getDocFromServer(ref(db,c,uid))).exists(),true);}});
test('S21 DENY unrelated school profiles; own student profile now allowed',async()=>{for(const [uid,c,id] of [['student','students','student2'],['teacher','teachers','teacher'],['parent','parents','parent'],['parent','students','student']]) await assertFails(getDocFromServer(ref(client(uid),c,id))); await assertSucceeds(getDocFromServer(ref(client('student'),'students','student')));});
