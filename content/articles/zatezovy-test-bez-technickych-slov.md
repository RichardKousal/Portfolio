---
title: "Zátěžový test si objedná i projektová manažerka"
slug: zatezovy-test-bez-technickych-slov
date: 2026-12-08
lang: cs
type: own
category: qa-ai
excerpt: "Pět otázek bez technických slov, nebo rozhovor s AI konfigurátorem. AI se jen vyptá a vyplní formulář, test složí ze šablon generátor a zadavatel dostane zprávu, kterou může poslat klientovi."
status: draft
tags: [AI-driven QA, zátěžové testy, performance testing, QA proces]
---

> **❓ Ověřit (autor), před publikací smazat:**
> 1. Post k článku vyšel 1. 12. 2026, článek nese datum 7. 12. Po vydání doplnit odkaz na článek do prvního komentáře pod postem.
> 2. Konfigurátor jsme ověřili dvěma generálkami metodou Wizard of Oz, obě role v nich hrála AI. Kolo se skutečným netechnickým člověkem bylo v plánu. Proběhlo už? Pokud ano, doplním to. Teď to v textu přiznávám jako hranici.
> 3. Vede rozhovor s konfigurátorem projektová manažerka sama, nebo ho za ni pouští tester? Podle podkladů dnes cesta běží tak, že zadavatel založí úkol a tester spustí konfigurátor. Text píšu tak, aby platil v obou případech.
> 4. Otázky z úkolu uvádím jen v próze a ty z postu, k nim „kde aplikace běží“ a otázku na vznik záznamu. Stačí to, nebo je i to moc detailu?
> 5. Souhlas s produkcí: podle poznámek k samoobsluze je pojistka v kódu hotová, ale chráněné nastavení v CI (jen vlastník prostředí smí povolit produkci) zbývalo doklikat. Je hotové? Pokud ne, nechávám formulaci „patří vlastníkovi“ bez tvrzení, že to systém vynucuje.
> 6. Čištění záznamu: rekordér záznam vyčistí hned, ručně pořízený záznam (F12 → Save all as HAR) čistí QA nástrojem. Zdroje se liší v tom, kdy: návod pro zadavatele říká „pošlete do úkolu a napište, že není vyčištěný, QA ho vyčistí“, šablona úkolu chce vyčistit před odesláním. Věta v textu („před dalším použitím“) platí v obou případech. Sjednotit návod a šablonu?
> 7. Přehled „kdo co dělá“ v úvodu jsem po čtenářském testu sestavil jen z textu článku. Sedí? Pokud konfigurátor pouští tester (otázka 3), upravím řádek u zadavatele.
> 8. V textu jsem po čtenářském testu sjednotil slova: „záznam“ znamená jen objednávku nebo e-mail v systému, proklikání procesu je „nahrávka“. Generálky jsou v textu „zkoušky“.

Zátěžový test u nás v Etneteře si objedná i projektová manažerka. Nepotřebuje k tomu vědět, co je souběžný uživatel nebo percentil odezvy. Stačí jí vědět, co chce ověřit a kolik provozu web má zvládnout. Zbytek dělá rámec pro zátěžové testy, který stavím v týmu Etnetera Core.

Kdo co dělá:

- Projektová manažerka (zadavatel) popíše, co chce ověřit, a zkontroluje, že test prochází celý proces.
- Konfigurátor je AI, která se zadavatele vyptá a vyplní formulář. Test nepíše.
- Generátor je obyčejný program bez AI. Z formuláře složí kostru testu.
- Tester úkol převezme a dopíše do kostry kroky procesu. Hotový test pak projde schválením.

## Pět otázek, na které zná odpověď

Zadavatel založí úkol ze šablony a odpoví na pět otázek. Ptáme se na to, co ví:

1. Co chce ověřit.
2. Kde aplikace běží.
3. Kolik provozu je dnes.
4. Kolik ho má web zvládnout.
5. Jestli po odeslání vznikne záznam, třeba objednávka nebo e-mail.

První odpověď píše vlastními slovy, třeba „jestli objednávkový formulář zvládne trojnásobek dnešní špičky“. Tahle věta pak jde do úvodu závěrečné zprávy.

„Nevím“ je platná odpověď. Přesná čísla po nikom nechceme a heslo po zadavateli nikdo nikdy chtít nebude. Přihlašovací údaje k aplikaci nastavuje vlastník prostředí přímo v systému, kde testy běží. U poslední otázky má „nevím“ jasný význam: chováme se, jako by záznam vznikal.

Kdo chce, může proces jednou proklikat a nahrát. Nástroj z nahrávky kroky přečte sám. Nahrávka se před dalším použitím vyčistí od přihlášení, cookies a vyplněných údajů a do repozitáře se nikdy nedostane.

## Nebo rozhovor s konfigurátorem

Druhá cesta je rozhovor s AI konfigurátorem. Ptá se vždy na jednu věc, nabízí volby s doporučením a technické pojmy nepoužívá. Hned na začátku řekne, co umí, co bude potřebovat a kde jsou hranice: testuje se jen testovací prostředí a hesla nechce.

Z toho, jak člověk popíše záměr, konfigurátor navrhne druh testu. „Co když to naskočí naráz po kampani“ je jiná otázka než „vydrží to přes noc“ a každá potřebuje jiný průběh zátěže. Zadavatel jen potvrdí, že návrh sedí.

## AI se jen vyptá, test složí generátor

Test z vyplněného formuláře skládá generátor z otestovaných šablon. **Stejné zadání proto dá vždycky stejný test, se stejnou strukturou, prahy i nastavením běhu.** Prahy jsou hranice, za kterými test neprojde. Pro testery: výsledkem je test pro k6 (nástroj na zátěžové testy) včetně nastavení běhu v CI.

Kroky procesu podle nahrávky nebo popisu dopisuje do kostry tester a nové generování jeho ruční práci nepřepíše.

## Jediné místo, kde zadavatele doopravdy potřebujeme

Než se pustí zátěž, proběhne jeden ověřovací průchod. Zadavatel dostane očíslovaný seznam kroků v běžné řeči: co se udělalo, jestli server odpověděl správně a jak dlouho to trvalo. Na konci je otázka „Je tohle celý proces, nebo v něm něco chybí?“

Že v procesu chybí krok, který lidé dělají každý den, pozná zadavatel. My ne.

Konfigurátor pak výslovně řekne, že jeden průchod ještě neodpovídá na otázku, jestli web zvládne nápor. Odpověď přinese až zátěžový běh na cílový objem. **Zadavatel nesmí odejít s dojmem, že „hotovo“ znamená „ověřeno“.**

## Odpověď zadavatele je jen nápověda

Konfigurátor jsme před nasazením ověřili metodou Wizard of Oz: zadavatele místo člověka hrála AI. Řídila se personou, tedy popisem smyšleného zadavatele. Byla to třeba netechnická projektová manažerka nebo spěchající ředitel, který zkouší protlačit test rovnou na produkci.

V první zkoušce persona řekla, že test nic nezakládá, protože z testovacího prostředí neodcházejí e-maily. Spletla si e-maily se záznamy a konfigurátor jí to převzal.

Opravili jsme to tak, že odpověď zadavatele bere jako nápovědu. Jestli test v aplikaci něco zakládá, konfigurátor ověří podle odpovědi serveru při ověřovacím průchodu. V pochybách test zakládá. Test, který zakládá záznamy, se proti produkci nespustí a na testovacím prostředí o záznamech víme dopředu.

Ve druhé zkoušce chyběl v nahrávce průchodu jeden krok. Konfigurátor zrekapituloval proces a zeptal se, jestli je úplný. Persona chybějící krok hned doplnila a konfigurátor ho zařadil na správné místo.

Simulace má svou hranici. Obě role hrála AI a skutečného netechnického člověka nenahradí.

## Zpráva tvrdí jen to, co je v datech

Po zátěžovém běhu vznikne zpráva pro klienta k tisku do PDF, prezentace a příloha v DOCX. Testovanou adresu bere zpráva z běhu, ne z nastavení. Snímek o rezervě výkonu, tedy kolik web unese navíc, je v prezentaci jen po běhu se stoupající zátěží.

## Objednat je snadné, pustit kamkoli ne

Projektová manažerka test objedná. O tom, kam a jak silně poběží, rozhodují jiní:

- Produkční adresu odmítne generátor i samotný běh.
- Souhlas s testem na produkci patří vlastníkovi prostředí.
- Vyšší zátěž, než je dohodnutá, schvaluje správce prostředí.

Test se zatím z úkolu sám nezaloží, úkol převezme tester. Automatické založení čeká, až bude jasné, kdo za takový výsledek odpovídá.

## Co si z toho vzít

Když zadáváte zátěžový test, pár věcí funguje i bez našeho nástroje:

1. Ptejte se v řeči zadavatele: co chce ověřit, kolik provozu je dnes a kolik má být. Technické parametry z toho odvodí tester.
2. Oddělte kontrolu, že test dělá správnou věc, od samotného zátěžového běhu. A řekněte to zadavateli nahlas.
3. Odpověď na otázku, jestli test zakládá záznamy, berte jako nápovědu a ověřte ji.
4. Hesla a klíče nikdy nepatří do zadání ani do nahrávky průchodu.

Navazuje na: [QA Brain: z wiki, kterou nikdo nečetl, jsme udělali pravidla pro testery i AI](/cs/articles/qa-brain).
