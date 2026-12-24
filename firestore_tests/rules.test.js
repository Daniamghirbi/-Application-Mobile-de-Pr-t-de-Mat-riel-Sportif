import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, setDoc, updateDoc, writeBatch } from 'firebase/firestore';

let env;
const db = (uid) => env.authenticatedContext(uid).firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sport',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    const membre = (role, statut) => ({ nom: 'Test', role, statut });
    await setDoc(doc(d, 'membres/alice'), membre('membre', 'actif'));
    await setDoc(doc(d, 'membres/bob'), membre('membre', 'actif'));
    await setDoc(doc(d, 'membres/sam'), membre('membre', 'suspendu'));
    await setDoc(doc(d, 'membres/admin'), membre('admin', 'actif'));
    await setDoc(doc(d, 'materiel/ballon'), { nom: 'Ballon', disponible: true, etat: 'bon' });
    await setDoc(doc(d, 'materiel/casse'), { nom: 'Filet', disponible: true, etat: 'horsService' });
  });
});

function reserver(uid, id, jours, { materiel = 'ballon', verrous = jours } = {}) {
  const d = db(uid);
  const batch = writeBatch(d);
  batch.set(doc(d, `emprunts/${id}`), {
    membreId: uid, materielId: materiel, statut: 'en attente', jours,
    datePret: new Date(jours[0]), dateRetourPrevue: new Date(jours.at(-1)),
  });
  for (const j of verrous) batch.set(doc(d, `materiel/${materiel}/creneaux/${j}`), { empruntId: id });
  return batch.commit();
}
const quinzaine = (n) => Array.from({ length: n }, (_, i) => `2027-01-${String(i + 1).padStart(2, '0')}`);

test('un membre actif réserve, même 14 jours', async () => {
  await assertSucceeds(reserver('alice', 'e1', quinzaine(14)));
});
test('plus de 14 jours est refusé', async () => {
  await assertFails(reserver('alice', 'e1', quinzaine(15)));
});
test('double emprunt refusé si un seul jour se chevauche', async () => {
  await assertSucceeds(reserver('alice', 'e1', ['2027-01-01', '2027-01-02']));
  await assertFails(reserver('bob', 'e2', ['2027-01-02', '2027-01-03']));
  await assertSucceeds(reserver('bob', 'e3', ['2027-01-03']));
});
test('réservation sans verrou, matériel hors service ou membre suspendu : refus', async () => {
  await assertFails(reserver('alice', 'e1', ['2027-01-01'], { verrous: [] }));
  await assertFails(reserver('alice', 'e1', ['2027-01-01'], { materiel: 'casse' }));
  await assertFails(reserver('sam', 'e1', ['2027-01-01']));
});
test('annuler libère les jours, sans pouvoir valider soi-même', async () => {
  await reserver('alice', 'e1', ['2027-01-01']);
  const d = db('alice');
  await assertFails(updateDoc(doc(d, 'emprunts/e1'), { statut: 'approuvé' }));
  await assertFails(deleteDoc(doc(d, 'materiel/ballon/creneaux/2027-01-01')));
  const batch = writeBatch(d);
  batch.update(doc(d, 'emprunts/e1'), { statut: 'annulé' });
  batch.delete(doc(d, 'materiel/ballon/creneaux/2027-01-01'));
  await assertSucceeds(batch.commit());
  await assertSucceeds(reserver('bob', 'e2', ['2027-01-01']));
});
test('un membre ne voit pas les emprunts des autres, l’admin oui', async () => {
  await reserver('alice', 'e1', ['2027-01-01']);
  await assertSucceeds(getDoc(doc(db('alice'), 'emprunts/e1')));
  await assertFails(getDoc(doc(db('bob'), 'emprunts/e1')));
  await assertSucceeds(getDoc(doc(db('admin'), 'emprunts/e1')));
  await assertSucceeds(updateDoc(doc(db('admin'), 'emprunts/e1'), { statut: 'approuvé' }));
});
test('rôle et statut protégés, inventaire réservé à l’admin', async () => {
  await assertFails(updateDoc(doc(db('sam'), 'membres/sam'), { statut: 'actif' }));
  await assertFails(updateDoc(doc(db('alice'), 'membres/alice'), { role: 'admin' }));
  await assertSucceeds(updateDoc(doc(db('alice'), 'membres/alice'), { nom: 'Alice' }));
  await assertFails(setDoc(doc(db('alice'), 'materiel/x'), { nom: 'X' }));
  await assertSucceeds(setDoc(doc(db('admin'), 'materiel/x'), { nom: 'X' }));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'materiel/ballon')));
});
test('messages : identité vérifiée et suspendus bloqués', async () => {
  const msg = (uid) => ({ uid, contenu: 'Bonjour', dateEnvoi: new Date() });
  await assertSucceeds(setDoc(doc(db('alice'), 'messages/m1'), msg('alice')));
  await assertFails(setDoc(doc(db('alice'), 'messages/m2'), msg('bob')));
  await assertFails(setDoc(doc(db('sam'), 'messages/m3'), msg('sam')));
  await assertFails(deleteDoc(doc(db('bob'), 'messages/m1')));
  await assertSucceeds(deleteDoc(doc(db('admin'), 'messages/m1')));
});
