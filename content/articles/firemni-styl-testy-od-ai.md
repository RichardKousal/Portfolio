---
title: "Testy od AI ve firemním stylu: proč jsme nejdřív přepsali vlastní testy"
slug: firemni-styl-testy-od-ai
date: 2027-02-02
lang: cs
type: own
category: qa-ai
excerpt: "AI teď píše testy jako naši testeři: page objecty, data v JSON a kroky pojmenované větami ze scénáře. Když jsme na nové ověřování napsali testy, prošla jimi i schválně pokažená verze s osmi chybami. Tak jsme nejdřív přepsali testy."
status: draft
tags: [AI-driven QA, Playwright, page object, důvěra v testy]
---

> **❓ Ověřit (autor), před publikací smazat:** (1) Dvě nové pojistky (chyba podstrčená naslepo, data předem) a pravidlo „věřit jen díky kontrole, která v běhu skutečně proběhla“ popisuju jako zavedené (rozhodnutí 3. 12.: brát jako hotové). V gitu jsou k 2. 12. commitnuté čtení firemního stylu a psaní testů do projektu, pojistky a poslední oprava po oponentovi commit ještě nemají. Sedí to k 1. 2.? (2) Firemní styl k 2. 12. nebyl změřený na laboratorní aplikaci s 26 podstrčenými chybami. Pokud měření do vydání proběhne, doplnit výsledek do oddílu „Co zbývá“. (3) Text dost podrobně popisuje firemní šablonu Etnetery. Dát přečíst Tereze? (4) Čtenář se ptal, jestli je shoda osmi testů ověřování a osmi chyb v prvním kole náhoda a co dělaly zbylé čtyři chyby. Text to neříká. Doplnit? (5) Část o firemní šabloně jsem zkrátil na tři body. Vypadly zprávy „čekám …“ u kontrol a ID scénáře v názvu testu. Nechybí?

Když AI začala psát testy v našem firemním stylu, museli jsme upravit i ověřování. Tak říkáme kódu, který test od AI prožene zkouškami s podstrčenou chybou a rozhodne o verdiktu, tedy jestli se testu dá věřit. Než jsme úpravu začali programovat, napsali jsme na ni osm testů. Jiný AI agent pak schválně postavil pokaženou verzi ověřování s osmi chybami a ta prošla všemi osmi testy.

Tak jsme nejdřív přepsali vlastní testy.

*QA Control Center je systém, který stavím v Etnetera Core. Ze zadání vzniknou scénáře a z nich testy v Playwrightu (nástroj na automatické testy webu), AI navrhuje a tester rozhoduje. Víc v článku [Testy píše AI. Ne každé zelené fajfce se dá věřit](https://www.etnetera.cz/blog/testy-pise-ai-ne-kazde-zelene-fajfce-se-da-verit).*

## Testy aplikace píše AI, testy ověřování my

V článku vystupují dva druhy testů:

- Testy aplikace píše AI podle scénáře. Kde stojí jen „test“, jde o ně.
- Testy ověřování jsme napsali my. Hlídají, že ověřování rozhoduje správně, a právě ty jsme přepisovali.

AI tu má čtyři role:

- Autor píše testy aplikace.
- Agent pro podstrčené chyby vkládá do aplikace chyby a kód testu nevidí.
- Agent „věta proti kódu“ porovná větu scénáře s kontrolou, která ji v testu hlídá.
- Oponent staví pokažené verze ověřování a hledá v něm díry.

## Testy mají vypadat jako od testera

Test od AI musí někdo udržovat, většinou tester, který ho otevře za půl roku. Když vypadá jinak než ostatní testy v projektu, bude ho spíš obcházet než opravovat. Druhého prosince jsem proto rozhodl, že AI bude psát podle naší firemní šablony pro Playwright. Šablona mimo jiné předepisuje:

- Každá stránka má svůj page object, tedy jedno místo s popisem stránky a jejích kontrol. Testy ho sdílejí.
- Testovací data leží v samostatném JSON souboru.
- Každý krok testu je pojmenovaný doslova větou ze scénáře.

**Když test spadne, tester v reportu vidí větu ze zadání a hned ví, co aplikace nesplnila.**

## Kontroly se přestěhovaly do page objectů

Pro testera je to přehlednější, pro ověřování to byl problém. Verdikt „věřit“ stojí na jedné otázce: zčervenala pod podstrčenou chybou právě ta kontrola, která patří k dané větě scénáře?

Ověřování dosud hledalo padlou kontrolu jen v souboru s testem, podle čísla řádku. Kontrolu spadlou v page objectu tak mohlo splést s jinou kontrolou na stejném řádku testu.

Teď ověřování dohledá každé volání page objectu až ke konkrétní kontrole. Co dohledat nedokáže, skončí jako „neověřeno“ (test nic nedokázal) s důvodem, nikdy jako zelená.

## Přibyly dvě pojistky proti falešné zelené

K agentovi „věta proti kódu“ z článku o podstrčené chybě přibyly dvě pojistky:

- **Chybu podstrkává jiný agent naslepo.** Zná scénář a to, jak se má aplikace chovat, ale kód testu nevidí. Autor testu by chybu uměl napasovat přesně na prvek, který jeho test hledá.
- **Data se připraví předem** do JSON souboru. Kdyby si je test vybíral až za běhu podle toho, co má ověřit krok „Pak“, na rozbité aplikaci by vhodná data nenašel. Skutečná chyba by skončila jako „chybí data“. Když data chybí, výsledek je „neověřeno“.

## Pokažená verze prošla i přepsanými testy

- **První kolo:** pokažená verze ověřování s osmi chybami prošla všemi osmi testy ověřování. Dvě z chyb vedly k falešně zelené, další dvě nechaly stav „neověřeno“ bez upozornění zmizet z výsledku.
- **Druhé kolo:** po přepsání bylo testů ověřování sedmnáct. Nová pokažená verze se čtyřmi chybami jimi znovu prošla celá.
- **Třetí a čtvrté kolo**, už nad hotovým kódem, skončilo hodnocením oponenta „obstojí s výhradami“. Výhrady jsme opravili a pokryli dalšími testy ověřování.

Při psaní testů přímo do projektu našel oponent cestu k falešnému „věřit“. Kontrola stála uvnitř podmínky, takže se nespouštěla vždy. V čistém běhu neproběhla, pod podstrčenou chybou ano a zčervenala. Test dostal „věřit“, a na rozbité aplikaci přesto prošel.

Nálezy přicházely postupně a každý vypadal jinak. Přestali jsme je proto záplatovat jednotlivě a hledali společnou příčinu. Verdikt stál na tom, co je napsané v textu testu, a ne na tom, co se při běhu skutečně spustilo. **Dnes může test dostat „věřit“ jen díky kontrole, která v obou čistých bězích opravdu proběhla.**

Zpětně jsme prověřili dosavadní testy s verdiktem „věřit“. Kontrolu uvnitř podmínky neměl žádný.

## Co zbývá

Ověřování v kódu testu hledá známé způsoby zápisu. Kód v TypeScriptu celý nerozebírá, takže volání zapsané novým způsobem může proklouznout. Proto je volání, které ověřování nepozná, vždycky „neověřeno“.

Oponent několik takových míst našel a jsou opravená. Že další neexistují, tvrdit neumím.

## Co si z toho vzít

- Než napíšete kód, který rozhoduje o důvěře v testy, pusťte jeho testy proti schválně pokažené verzi. Když projde, opravte nejdřív testy.
- Chybu ať podstrkává někdo, kdo kód testu nevidí.
- Verdikt opírejte o to, co se při běhu opravdu spustilo. Text testu nestačí.
- Při přechodu na page objecty ověřte, že report dohledá kontrolu až do page objectu.

Navazuje na:

- [Podstrčená chyba: jak poznat, že test od AI opravdu něco hlídá](/cs/articles/podstrcena-chyba-verdikt-verit)
- [Zmrazené testy: regrese bez AI a se třemi výsledky](/cs/articles/zmrazene-testy-regrese)
