import { before, after, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, collection, getDocFromServer, getDocsFromServer, setDoc, updateDoc, deleteDoc, serverTimestamp } from 'firebase/firestore';

const projectId = 'demo-smart-discipline';
let env;
const profile = (uid, role, isActive = true) => ({name: uid, email: `${uid}@example.com`, role, isActive});
const client = (uid, verified = true) => env.authenticatedContext(uid, {email: `${uid}@example.com`, email_verified: verified}).firestore();
const ref = (db, uid) => doc(db, 'users', uid);
const change = (uid, role, isActive = true) => ({role, isActive, updatedBy: uid, updatedAt: serverTimestamp()});
const pending = uid => ({...profile(uid, 'pending', false), createdAt: serverTimestamp()});
before(async () => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, '127.0.0.1:8085', 'Run npm run emulator, not against a live project.');
  env = await initializeTestEnvironment({projectId, firestore: {host:'127.0.0.1',port:8085,rules:readFileSync(new URL('./firestore.rules', import.meta.url),'utf8')}});
});
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async ctx => {
    const db = ctx.firestore();
    for (const [uid, role, active] of [['admin','admin',true],['admin2','admin',true],['inactive-admin','admin',false],['student','siswa',true],['student2','siswa',true],['teacher','guru',true],['parent','orangtua',true],['pending','pending',false]]) {
      await setDoc(ref(db,uid), profile(uid,role,active));
    }
  });
});
after(async () => { if (env) await env.cleanup(); });

test('01 ALLOW verified student reads own profile', async () => {
  const snap = await assertSucceeds(getDocFromServer(ref(client('student'),'student')));
  assert.equal(snap.data().role, 'siswa');
});
test('02 DENY student promotes own role to admin', async () => assertFails(updateDoc(ref(client('student'),'student'),change('student','admin'))));
test('03 DENY student reads admin profile', async () => assertFails(getDocFromServer(ref(client('student'),'admin'))));
test('04 DENY student reads another student', async () => assertFails(getDocFromServer(ref(client('student'),'student2'))));
test('05 DENY student lists users', async () => assertFails(getDocsFromServer(collection(client('student'),'users'))));
test('06 ALLOW verified active admin lists users', async () => {const snap=await assertSucceeds(getDocsFromServer(collection(client('admin'),'users')));assert.equal(snap.size,8);});
test('07 ALLOW admin approves pending student', async () => {const db=client('admin');await assertSucceeds(updateDoc(ref(db,'pending'),change('admin','siswa')));assert.equal((await getDocFromServer(ref(db,'pending'))).data().role,'siswa');});
test('08 DENY anonymous read', async () => assertFails(getDocFromServer(ref(env.unauthenticatedContext().firestore(),'student'))));
test('09 DENY unverified student reads own profile', async () => assertFails(getDocFromServer(ref(client('student',false),'student'))));
test('10 ALLOW verified new user creates own pending profile', async () => assertSucceeds(setDoc(ref(client('new-user'),'new-user'),pending('new-user'))));
test('11 DENY new user creates admin profile', async () => assertFails(setDoc(ref(client('new-user'),'new-user'),{...pending('new-user'),role:'admin',isActive:true})));
test('12 DENY inactive admin assigns roles', async () => assertFails(updateDoc(ref(client('inactive-admin'),'pending'),change('inactive-admin','guru'))));
test('13 DENY admin changes another admin profile', async () => assertFails(updateDoc(ref(client('admin'),'admin2'),change('admin','siswa'))));
test('14 DENY admin grants new admin role', async () => assertFails(updateDoc(ref(client('admin'),'student'),change('admin','admin'))));
test('15 ALLOW admin deactivates and reactivates school account', async () => {const db=client('admin');await assertSucceeds(updateDoc(ref(db,'student'),change('admin','siswa',false)));assert.equal((await getDocFromServer(ref(db,'student'))).data().isActive,false);await assertSucceeds(updateDoc(ref(db,'student'),change('admin','siswa',true)));});
test('16 DENY admin deletes user profile', async () => assertFails(deleteDoc(ref(client('admin'),'student'))));

