---
title: "Zmrazené testy: regrese bez AI a se třemi výsledky"
slug: zmrazene-testy-regrese
date: 2027-01-12
lang: cs
type: own
category: qa-ai
excerpt: "Test od AI, který jednou dostane verdikt „věřit“, už znovu nepíšeme. Zmrazíme ho a v regresi ho pouští obyčejný Playwright. Výsledek má tři stavy: prošla, neprošla a neověřeno."
status: draft
tags: [AI-driven QA, Playwright, regrese, důvěra v testy]
---

> **❓ Ověřit (autor), před publikací smazat:** (1) Čísla z prvního zmrazení (43 testů, dvakrát 42 / 0 / 1, 16 a 15 minut, nový běh 41,5 minuty) pochází z klientského projektu. Klient ani aplikace v textu nejsou. Smí ta čísla ven? (2) Čtyři důvody z běhů 14–17 jsem zobecnil (třeba „jiná varianta téhož produktu“ místo konkrétního případu z projektu). Sedí to tak? (3) Čtenář se ptal, proč agent dřív psal test pro každý běh znovu. Doplnit jednu větu? (4) Věta „Mezi běhy jsme upravovali i scénář a pravidla pro agenta“ čtenáři oslabila argument: rozdíly mezi běhy mohly způsobit i tyhle úpravy. Vysvětlit, nebo vypustit?

Test, který AI jednou napíše a ověří, už po ní znovu psát nechci. V QA Control Center to ale až do konce listopadu neplatilo a regrese kvůli tomu dávala výsledky, se kterými se nedalo nic dělat. Teď ověřený test zmrazíme a v regresi ho bez AI pouští obyčejný Playwright (nástroj na automatické testy webu). Při prvním zmrazení dopadly dva běhy 43 testů po sobě stejně.

*QA Control Center je systém, který stavím v Etnetera Core. Ze zadání vzniknou scénáře a z nich testy v Playwrightu, AI navrhuje a tester rozhoduje. Víc v článku [Testy píše AI. Ne každé zelené fajfce se dá věřit](https://www.etnetera.cz/blog/testy-pise-ai-ne-kazde-zelene-fajfce-se-da-verit).*

## Stejné jméno, pokaždé jiný test

Dřív agent psal test pro každý běh znovu. Jméno zůstalo, kód byl pokaždé jiný. **Když test v pondělí projde a ve středu spadne, nevím, jestli se změnila aplikace, nebo test.**

Jeden delší scénář, který prochází aplikací přes několik obrazovek, skončil ve čtyřech bězích po sobě čtyřikrát jinak. Jednou dokonce prošel všemi zkouškami a dostal verdikt „věřit“:

- Poprvé test otevřel jinou variantu produktu, než o krok dřív našel. Podstrčená chyba se tak v kontrolovaném kroku nemohla projevit.
- Podruhé se část podstrčených chyb nedostala na stránku, kam test došel. Po úpravě vyhodnocení dostal test verdikt „věřit“.
- Potřetí test čekal na odpověď serveru, kterou agent jen odhadl a nikdy neviděl, a stál až do časového limitu.
- Počtvrté test nenašel vhodná testovací data a scénář přeskočil.

Mezi běhy jsme upravovali i scénář a pravidla pro agenta.

## Ověřený test se zmrazí, regrese běží bez AI

Od 26. listopadu platí: test, který jednou dostane verdikt „věřit“ (dvakrát čistě projde, chytí podstrčenou chybu a přežije neškodnou změnu), se zmrazí.

Zmrazený test se uloží beze změny, včetně toho, jak si před během hledá testovací data. V regresi ho pak pouští obyčejný Playwright. Bez agenta a bez jediného volání AI, takže regrese pokaždé spouští stejný kód a nic navíc nestojí.

Agent dál píše testy jen pro nové nebo změněné scénáře. Zmrazený test smí opravit jen tehdy, když spadne a člověk řekne „oprav“.

Před prvním zmrazením jsme ověřili, že ukládáme bajt po bajtu tu verzi, na které se zkoušely podstrčené chyby. Neověřené pozdější úpravy se do regrese nedostaly.

## Tři výsledky: prošla, neprošla, neověřeno

**Prošla.** Test proběhl a všechny kontroly sedí.

**Neprošla.** Tester vidí, na kterém kroku test spadl, co čekal, co se ukázalo, a snímek obrazovky. Třeba: Krok „Pak je v košíku jedna položka“: čekal jsem 1, ukázalo se 0.

**Neověřeno, vždycky s důvodem.** Třeba chybí testovací data. Nebo se mezitím změnil text scénáře a test je starší než zadání. Pak je v reportu na samostatném řádku upozornění „Test je starší než scénář“.

**Bez třetího stavu by test, který nic ověřit nemohl, vypadal v reportu jako zelený.**

## Dva běhy po sobě dopadly stejně

Napoprvé jsme zmrazili 43 testů a celou regresi pustili dvakrát po sobě. Oba běhy dopadly stejně:

- prošla: 42,
- neprošla: 0,
- neověřeno: 1.

Běhy trvaly 16 a 15 minut a stav se mezi nimi nezměnil u žádného testu.

To jedno „neověřeno“ bylo správně. Den předtím jsme v tom scénáři rozdělili složenou větu na dvě, aby každá měla vlastní kontrolu. Zmrazený test vznikl ještě podle staré verze. Na aplikaci prošel, ale zelený v regresi nebyl.

Ochranu jsme vyzkoušeli i schválně. V kopii scénáře jsme změnili jedno slovo. Test na aplikaci prošel a regrese vrátila „neověřeno: scénář se změnil“.

## Co nefungovalo

Jedna podstrčená chyba pro dlouhý scénář se při běhu na stránce vůbec neprojevila. Test prošel, ale nic tím nedokázal. Proč se to stalo, zatím nevíme. Že zmrazený test chybu chytí, doložila jiná podstrčená chyba ze stejného běhu.

Zastaralý test jsme chtěli nahradit novým, napsaným podle rozdělených vět. Běh trval 41,5 minuty a skončil „neověřeno“.

Test sice zčervenal na správném kroku. Ověřování ale nedokázalo potvrdit, že chybová zpráva říká, co test čekal a co se ukázalo. Nový test proto verdikt nedostal a v regresi zůstal starý, i s upozorněním.

**Raději mám v regresi starý test, u kterého je vidět, že je starý, než nový, kterému nevěřím.**

## Zmrazený test nejde potichu změnit

Dnes je zmrazených 64 testů. Každý nese otisk testu i pomocných souborů, které jeho kontroly používají. Otisk je kontrolní součet, který se při každé úpravě souboru změní.

Před spuštěním se otisky porovnají, a když některý nesedí, test se nepustí. Zelená tak nemůže pocházet z kódu, který nikdo neověřil.

## Co si z toho vzít

- Ověřený test už znovu nepište. Jinak z regrese nepoznáte, jestli se změnila aplikace, nebo test.
- Zmrazte přesně tu verzi, na které jste zkoušeli podstrčené chyby, a hlídejte ji otiskem souborů.
- Do reportu regrese přidejte stav „neověřeno“, vždycky s důvodem, třeba „test je starší než scénář“.

## Co bude dál

Další krok je zmrazovat i testy ve firemním stylu, kde kontroly sedí v page objectech, tedy ve sdílených souborech s popisem stránky a jejích kontrol. Otisk pak musí pokrýt i je.

Navazuje na:

- [Podstrčená chyba: jak poznat, že test od AI opravdu něco hlídá](/cs/articles/podstrcena-chyba-verdikt-verit)
- [QA Brain: z wiki, kterou nikdo nečetl, jsme udělali pravidla pro testery i AI](/cs/articles/qa-brain)
