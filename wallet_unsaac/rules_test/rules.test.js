// Pruebas de firestore.rules contra el emulador: no tocan producción.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

let env;

const movement = (uid, changes = {}) => ({
  title: 'Pasaje',
  category: 'Transporte',
  amount: 2.5,
  type: 'expense',
  date: new Date(),
  deletedAt: null,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  createdBy: uid,
  ...changes,
});

const ref = (context, owner = 'ana', id = 't1') =>
  doc(context.firestore(), `users/${owner}/transactions/${id}`);

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-wallet',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(async () => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await setDoc(ref(env.authenticatedContext('ana')), movement('ana'));
});

test('el dueño lee su movimiento', async () => {
  await assertSucceeds(getDoc(ref(env.authenticatedContext('ana'))));
});

test('otro usuario no puede leerlo ni borrarlo', async () => {
  const other = env.authenticatedContext('beto');
  await assertFails(getDoc(ref(other)));
  await assertFails(deleteDoc(ref(other)));
});

test('sin sesión no se lee nada', async () => {
  await assertFails(getDoc(ref(env.unauthenticatedContext())));
});

test('no se crea en la colección de otro usuario', async () => {
  const other = env.authenticatedContext('beto');
  await assertFails(setDoc(ref(other, 'ana', 't2'), movement('beto')));
});

for (const [name, changes] of [
  ['importe negativo', { amount: -1 }],
  ['importe en texto', { amount: '5' }],
  ['tipo desconocido', { type: 'otro' }],
  ['título vacío', { title: '' }],
  ['campo de más', { admin: true }],
  ['autor falso', { createdBy: 'beto' }],
]) {
  test(`dato inválido: ${name}`, async () => {
    const ana = env.authenticatedContext('ana');
    await assertFails(setDoc(ref(ana, 'ana', 't2'), movement('ana', changes)));
  });
}

test('al editar no se puede cambiar el autor', async () => {
  const ana = env.authenticatedContext('ana');
  await assertFails(
    updateDoc(ref(ana), { createdBy: 'beto', updatedAt: serverTimestamp() }),
  );
  await assertSucceeds(
    updateDoc(ref(ana), { amount: 3, updatedAt: serverTimestamp() }),
  );
});
