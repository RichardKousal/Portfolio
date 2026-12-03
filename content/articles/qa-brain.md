---
title: "QA Brain: z wiki, kterou nikdo nečetl, jsme udělali pravidla pro testery i AI"
slug: qa-brain
date: 2026-12-08
lang: cs
type: own
category: qa-ai
excerpt: "Co je QA Brain, s čím pomáhá testerům a jak z naší QA wiki vznikl katalog 157 pravidel se stálými ID, podle kterých pracují lidé i AI agenti."
status: draft
tags: [AI-driven QA, QA Brain, Playwright, QA proces]
---

> **❓ Ověřit (autor), před publikací smazat:** (1) Smí článek o QA Brainu vyjít na osobním webu dřív, než o něm Etnetera řekne něco oficiálně? Strategie doporučuje dát ho přečíst Tereze. (2) Výčet konektorů (Jira, Confluence, Figma, Testmo, Azure DevOps) veřejně ano? (3) Původní „snížit ji potichu nemůže“ text teď vykládá tak, že projekt smí závažnost snížit jen výjimkou s důvodem a datem vypršení. Sedí to?

Naši QA wiki skoro nikdo nečetl. Byly v ní standardy, checklisty a postupy, které někdo kdysi pečlivě sepsal. Jenže to byla próza a nedalo se na ni odkázat v code review ani změřit, jestli ji projekt dodržuje. Když se něco změnilo, nikdo nevěděl, kterých projektů se to týká.

QA Brain začal dřív a jinde, u automatických testů v Playwrightu (nástroji na automatické testy webu). Psali a kontrolovali jsme je s AI agenty a ti potřebovali pravidla, podle kterých se budou řídit. Wiki jsme do QA Brainu přidali až potom. Tak vznikl katalog 157 pravidel se stálými ID, se kterým dnes pracují testeři i agenti.

## Co je QA Brain

QA Brain je společný mozek našeho QA v Etnetera Core. Všechno, co víme o dobrém testování, je na jednom místě a v podobě, se kterou umí pracovat lidé i agenti. Tester s ním pracuje ve svém AI asistentovi.

Je to interní nástroj Etnetery, stáhnout si ho nejde. Principy, na kterých stojí, si ale může vzít kdokoli.

QA Brain má tři části:

- **Katalog pravidel.** Dnes 157 položek, každá se stálým ID.
- **Návody.** Jak psát scénáře, vybrat, co testovat, dělat review, rozebrat pád testu nebo sepsat testlog a bug.
- **Agenti a dovednosti**, tedy připravené postupy pro konkrétní úkol. Tester je v asistentovi spouští a všichni se řídí stejným katalogem.

## Jak z wiki vznikla pravidla

Nabízelo se nasypat celou wiki do modelu a doufat. To jsme neudělali. **Každou stránku jsme rozřadili do jedné ze tří hromádek: pravidlo, návod, nebo pryč.** Zastaralé věci jsme vědomě vyhodili.

Z pravidel vznikl katalog. Každé pravidlo má:

- **stálé ID**, které se nikdy nepřečísluje ani znovu nepoužije,
- **závažnost**: blocker, high, medium, nebo low,
- **způsob kontroly**: hlídá ho lint, tedy automatická kontrola kódu v pipeline, posuzuje ho agent, nebo kombinace obojího, kdy lint najde podezřelé místo a agent rozhodne, jestli tady vadí.

Pravidla pokrývají automatizaci v Playwrightu i ruční QA: scénáře, testlogy, hlášení chyb, analýzy a reporty. Dvě ukázky:

- Test musí obsahovat aspoň jednu smysluplnou kontrolu chování, které má v názvu.
- Nestabilní test se nesmí „opravit“ oslabením kontroly, delším čekáním nebo opakováním, pokud nevíme, proč padá.

ID se pak objevuje všude: v nálezu agenta, v code review, ve výjimce projektu i v historii změn. Na pravidlo se dá odkázat jedním slovem.

## S čím testerovi pomáhá

Tester otevře projekt ve svém AI asistentovi a požádá o konkrétní věc. QA Brain mu pomůže:

- napsat testovací scénáře ze zadání nebo user story,
- rozhodnout, co testovat a co klidně vynechat, a připravit regresní sadu,
- napsat nebo opravit test v Playwrightu a před mergem říct, které nálezy merge opravdu blokují,
- zjistit, proč test spadl a jestli je chyba v aplikaci, v testu, nebo v prostředí.

A dál testlogy, bugy, testovací data a rizika. Agent přitom čte i nástroje, se kterými tým pracuje: Jiru, Confluence, Figmu, Testmo nebo Azure DevOps.

## Výjimka z pravidla má datum vypršení

Pravidla jsou společná, projekty ne. Každý projekt má vlastní popis toho, jak u něj testování vypadá. Závažnost pravidla si v něm může zvýšit. Snížit ji může jen výjimkou.

Výjimka musí mít důvod a datum, kdy vyprší. Jinak se z ní stane trvalý stav, na který všichni zapomenou.

## Změna pravidla je jako změna softwaru

Co se naučíme na jednom projektu, dostane se do pravidel pro všechny. Změna pravidla proto musí být stejně opatrná jako změna kódu a pravidla mají verze jako software. **Nové blokující pravidlo může shodit pipeline, která byla včera zelená.**

Pravidla mají i vlastní regresní testy. Sada vzorových případů hlídá, aby změna pravidla potichu nezměnila, u kterého případu se pravidlo ozve a u kterého ne.

Nové pravidlo nejdřív pustíme nanečisto na naše testovací sady a spočítáme, kolikrát by se ozvalo. Pravidlo na typovaná testovací data, kde má každá hodnota předepsaný typ, by se ozvalo zhruba na 250 místech v osmi sadách. Proto v lintu nejdřív jen varuje a nikomu nezčervená pipeline.

## Co nefungovalo

První nasazení na skutečný projekt nás vrátilo na zem:

- tři z dvanácti lint pravidel byla špatně nastavená, místo rizika hlídala jen to, jak kód vypadá,
- po jejich úpravě klesl počet nálezů z 301 na 168, skoro polovinu hlášení tedy způsobilo jejich špatné nastavení,
- pravidla na syntaxi seděla napoprvé, pravidla na strukturu ne.

Skutečná instalace pak našla tři chyby, které by čtení kódu nenašlo nikdy. Instalátor, který mazal i cizí agenty v projektu. Vyhledávání souborů, které vynechalo jednu složku. A kontrolu, která odmítala nastavení vytvořené naším vlastním agentem.

**Pravidlo má hlídat riziko, ne vzhled kódu.** Kontrola, která hned první den shodí pipeline kvůli starému dluhu, se do týdne vypne. Proto dnes nová pravidla nejdřív varují a dluh dostane vlastníka dřív, než se z varování stane chyba.

## Co si z toho vzít

Nemusíte mít QA Brain, abyste použili jeho principy:

- **Dejte pravidlům stálé ID.** Pak se na ně dá odkázat v review, v nálezu i ve výjimce.
- **Výjimka vždy s důvodem a datem vypršení.** Jinak se z ní stane trvalý stav.
- **Nové pravidlo nejdřív nanečisto.** Spočítejte, kolikrát by se ozvalo, než ho zapnete.
- **Nejdřív varovat, pak blokovat.** Starý dluh potřebuje vlastníka dřív, než shodí pipeline.
- **Pravidlo má hlídat riziko.** Když hlídá jen to, jak kód vypadá, bude hlásit nesmysly.

## Co bude dál

V další verzi přibudou pravidla na typovaná testovací data a na pořadí metod v page objectech, tedy souborech s popisem stránky a jejích kontrol. O jednotlivých částech QA Brainu budu psát postupně, třeba o agentovi, který v aplikaci hledá místa, kde by chyba bolela nejvíc.

Související:

- [Testy píše AI. Ne každé zelené fajfce se dá věřit](https://www.etnetera.cz/blog/testy-pise-ai-ne-kazde-zelene-fajfce-se-da-verit)
