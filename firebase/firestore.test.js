import { after, before, test } from 'node:test';
import { readFile } from 'node:fs/promises';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc, writeBatch,
} from 'firebase/firestore';

let entorno;
let usuario;
let administrador;

before(async () => {
  entorno = await initializeTestEnvironment({
    projectId: 'demo-interphone',
    firestore: {
      rules: await readFile(new URL('./firestore.rules', import.meta.url), 'utf8'),
    },
  });

  await entorno.withSecurityRulesDisabled(async contexto => {
    const db = contexto.firestore();
    await setDoc(doc(db, 'users/ana'), { role: 'usuario', extension: '101' });
    await setDoc(doc(db, 'users/luis'), { role: 'usuario', extension: '102' });
    await setDoc(doc(db, 'users/admin'), { role: 'administrador' });
  });
  usuario = entorno.authenticatedContext('ana').firestore();
  administrador = entorno.authenticatedContext('admin').firestore();
});

after(async () => {
  await entorno?.cleanup();
});

test('el historial solo acepta creación válida y lectura del dueño', async () => {
  const llamada = {
    numero: '102', tipo: 'recibida', fecha: serverTimestamp(), duracion: 7,
  };
  const propia = doc(usuario, 'users/ana/Llamadas/recibida');
  await assertSucceeds(setDoc(propia, llamada));
  await assertSucceeds(getDoc(propia));
  await assertFails(updateDoc(propia, { duracion: 8 }));
  await assertFails(setDoc(doc(usuario, 'users/luis/Llamadas/ajena'), llamada));
  await assertFails(getDoc(doc(administrador, propia.path)));
  await assertFails(setDoc(doc(usuario, 'users/ana/Llamadas/invalida'), {
    ...llamada, tipo: 'perdida',
  }));
});

test('el usuario reporta su estado y administración cambia la extensión', async () => {
  const perfil = doc(usuario, 'users/ana');
  await assertSucceeds(updateDoc(perfil, {
    sip_registrado: true, sip_actualizado: serverTimestamp(),
  }));
  await assertFails(updateDoc(perfil, {
    role: 'administrador', sip_registrado: true, sip_actualizado: serverTimestamp(),
  }));
  await assertFails(updateDoc(perfil, { extension: '103' }));
  await assertFails(getDocs(collection(usuario, 'users')));
  await assertSucceeds(getDocs(collection(administrador, 'users')));
  const asignacion = doc(administrador, 'users/ana');
  await assertFails(updateDoc(asignacion, { extension: '103' }));
  const lote = writeBatch(administrador);
  const reserva = doc(administrador, 'extensiones/103');
  const auditoria = doc(administrador, 'users/ana/asignacionesExtension/prueba');
  lote.set(reserva, { usuarioUid: 'ana' });
  lote.update(asignacion, { extension: '103' });
  lote.set(auditoria, {
    administradorUid: 'admin', extension: '103', fecha: serverTimestamp(),
  });
  await assertSucceeds(lote.commit());
  await assertSucceeds(getDoc(reserva));
  await assertSucceeds(getDoc(auditoria));
  await assertFails(updateDoc(asignacion, { extension: 'no válida' }));
});
