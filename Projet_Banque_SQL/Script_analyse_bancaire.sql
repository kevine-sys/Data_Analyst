

	--------------Insertion des données----------
truncate table transactions, clients, comptes restart identity cascade;
	-- Insertion des clients
	insert into clients(nom, prenom, email, date_de_naissance, statut_professionnel) values
	('MBA', 'kevin', 'kevineMba@gmail.com', '2001-12-01', 'Etudiant'),
	('PIERRE', 'Jean', 'jeanP@gmail.com', '1980-11-26', 'Data Analyst'),
	('DUBOIS', 'hugues', 'duboisH@gmail.com', '1999-04-01', 'Data scientist'),
	('MASIA', 'Joelle', 'MJ@gmail.com', '2004-06-29', 'Etudiante'),
	('MACHINE', 'Learnia', 'machineLearn@gmail.com', '1985-01-24', 'RH');

	-- Insertion des comptes (les comptes sont liés aux  client_id)
	insert into comptes(client_id, type_compte, solde) values
	(1, 'Courant', '200000.00'),
	(1, 'Epargne', '150000'),
	(2, 'Courant', '3509000'),
	(3, 'Epargne', '4500000'),
	(4, 'Courant', '540000'),
	(2, 'Epargne', '540000');

	-- Insertion des Transactions (elles sont liées aux compte_id)
	insert into transactions(compte_id, type_transaction, montant) values
	(1, 'Dépot', '5000'),
	(1, 'Retrait', '20000'),
	(5, 'Dépot', '15000'),
	(4, 'Dépot', '35000'),
	(5, 'Retrait', '45000'),
	(3, 'Dépot', '3200');



    -------------QUELQUES REQUETES SQL---------------


-- 1. Le solde total générer par la banque
select sum(solde) as total_tresorerie
from comptes;


-- 2. Le profil client moyen (le nombre de client par statut_pro)
select statut_professionnel, count(*) as nombre_de_clients
from clients
group by statut_professionnel
order by nombre_de_clients DESC;


-- 3. Classement des clients les plus riches (nom, prenom, email).
select cl.client_id, cl.nom, cl.prenom, cl.email, sum(solde) as patrimoine_total
from clients cl
inner join comptes co on cl.client_id = co.client_id
group by cl.client_id, cl.nom, cl.prenom
order by patrimoine_total DESC;


-- 4. Le volume d'activité (Le nombre toatal de transactions)
select type_transaction, count(*) as volume_operations, sum(montant) as flux_financier_total --en y intégrant aussi les montant totaux
from transactions
group by type_transaction;


-- 5. ALerte Risque/ Blanchiment (Identifacation des transaction unique depassant un certain seuil)
select transaction_id, compte_id, type_transaction, montant, date_transaction
from transactions
where montant > 500000.00
order by montant desc;

-- 6. Analyse des comptes inactifs (Les comptes n'ayant réalisé aucunes transactions)
select co.compte_id, co.type_compte, co.solde, cl.nom, cl.prenom
from comptes co
join clients cl on cl.client_id = co.client_id
left join transactions tr on co.compte_id = tr.compte_id
where tr.transaction_id is null;


-- 7. Calcul de l'age des clients
select round(avg(extract(year from age(current_date, date_de_naissance)))) as age_moyen_client
from clients;


-- 8. Moyenne des soldes par type de comptes (Courant vs Epargne)
select type_compte, round(avg(solde), 2) as solde_moyenne
from comptes
group by type_compte;


-- 9. Le client ayant fait le plus gros retrait
select cl.nom, cl.prenom, tr.montant as montant_retrait, tr.date_transaction
from transactions tr
join comptes co on tr.compte_id = co.compte_id
join clients cl on co.compte_id = cl.client_id
where tr.type_transaction = 'Retrait'
order by tr.montant desc
limit 1;


-- 10. Taux de detention (Le client qui possède les deux types de comptes)
select count(distinct c1.client_id) as client_multi_equipes
from comptes c1
join comptes c2 on c1.client_id = c2.client_id
where c1.type_compte = 'Courant' and c2.type_compte = 'Epargne';