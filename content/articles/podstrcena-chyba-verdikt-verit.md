---
title: "Podstrčená chyba: jak poznat, že test od AI opravdu něco hlídá"
slug: podstrcena-chyba-verdikt-verit
date: 2027-01-05
lang: cs
type: own
category: qa-ai
excerpt: "Zelený test říká jen, že nic nespadlo. Jak v QA Control Center testům od AI schválně podstrkáváme chyby, než jim dáme verdikt „věřit“, a co nám to ukázalo."
status: draft
tags: [AI-driven QA, QA Control Center, Playwright, důvěra v testy, fault injection]
---

> **❓ Ověřit (autor), před publikací smazat:** (1) Příklad s košíkem ve druhé zkoušce je ilustrační, ne konkrétní test z projektu. Sedí takhle? (2) Tři slabé kontroly v části „Na začátku to nevycházelo“ jsou skutečné z měření 20. 11., popsané bez klienta a bez sortimentu. Jsou dost anonymní? (3) Odstavec o testech, které hledaly prvek podle pořadí sloupce nebo podle id, je z měření na cvičné aplikaci 26. 11. (architektonický dluh), ne z podkladů postu. Nechat? (4) Oddíl „Co si z toho vzít“: Richard potvrdí formulaci. (5) „Z prvních pěti vzorků“ jsem přepsal na „z prvních pěti testů“. Šlo opravdu o testy? (6) Čtenář nevěděl, co se změnilo mezi špatným začátkem a desítkami testů s verdiktem „věřit“. Větu jsem přesunul k testům, které neprojdou. Doplnit, co pomohlo?

Jak poznám, že test opravdu něco hlídá? Schválně mu podstrčím chybu a dívám se, jestli ji chytí. Když jsme to zkusili na hotových testech od AI, v 7 z 27 kroků, ke kterým test vůbec došel, prošel i s podstrčenou chybou.

*QA Control Center je systém, který stavím v Etnetera Core. Ze zadání vzniknou scénáře a z nich testy v Playwrightu (nástroj na automatické testy webu), AI navrhuje a tester rozhoduje. Víc v článku [Testy píše AI. Ne každé zelené fajfce se dá věřit](https://www.etnetera.cz/blog/testy-pise-ai-ne-kazde-zelene-fajfce-se-da-verit).*

## Proč nestačí zelená

Zelený test říká jen to, že nic nespadlo. Neříká, jestli by spadl, kdyby se něco rozbilo. AI navíc dokáže napsat test, který vypadá přesvědčivě a projde vždycky.

Proto chyby podstrkáváme. V testování se tomu říká vkládání chyb (fault injection). My z něj děláme podmínku pro verdikt, tedy rozhodnutí, jestli se testu dá věřit.

**Test od AI dostane verdikt „věřit“ až po třech zkouškách.** Provádí je kód, kterému říkáme ověřování.

## Tři zkoušky: dva běhy, chyba, neškodná změna

Scénář se skládá z vět. „Pokud…“ popisuje výchozí stav, „Když…“ akci a „Pak…“ výsledek, který má zákazník vidět. V testu je každá věta samostatným krokem.

**Dva čisté běhy.** Test musí dvakrát po sobě projít.

**Podstrčená chyba.** Ke každé větě „Pak…“ podstrčíme chybu a test musí zčervenat přesně na kontrole, která k té větě patří.

Třeba scénář: zákazník vloží zboží do košíku a pak má košík ukázat jednu položku. Do odpovědi serveru podstrčíme prázdný košík. Když test spadne až o krok dál, protože mu vypršel čas na kliknutí, nepočítá se to.

Chybu vkládáme do odpovědi, kterou server posílá prohlížeči, takže aplikace ani test se kvůli tomu nemění. Chyba, která se v běhu na stránce neprojevila, se nepočítá, proto jsme každou předem vyzkoušeli na živé stránce.

**Neškodná změna.** Na stránce změníme něco, co výsledek nemění, třeba text kolem hodnoty. Test musí dál projít. Test, který padá na každou drobnost, je k ničemu stejně jako ten, který nepadne nikdy.

Třetí zkouška je tu proto, že podstrčená chyba změní jen hodnotu, třeba počet položek, a rozložení stránky nechá. Při měření na cvičné aplikaci měly verdikt „věřit“ i testy, které hledaly prvek podle pořadí sloupce v tabulce nebo podle id. Podstrčenou chybu chytily, shodilo je ale jiné pořadí sloupců nebo přejmenované id.

## Na začátku to nevycházelo

Z prvních pěti testů neprošel všemi zkouškami ani jeden. Ověřování tehdy nahlásilo tři rozpory, tedy místa, kde aplikace podle něj dělá něco jiného, než říká scénář. Všechny tři měly příčinu v testu.

Pak jsme podstrčené chyby pustili na hotové testy a krok po kroku měřili, jestli kontrola zčervená. Z 27 kroků, které šlo změřit:

- v 16 kontrola zčervenala, jak měla,
- v 7 krok prošel i s podstrčenou chybou,
- ve 3 test spadl na kliknutí nebo čekání, kterému vypršel čas, a vlastní kontrola kroku nezčervenala,
- v 1 test zčervenal o krok dřív, protože výsledek kontroloval už krok s akcí.

Dalších 21 kroků změřit nešlo, protože test i bez podstrčené chyby skončil dřív.

**Kontroly, které chybu nechytily, na první pohled vypadaly jako kontroly.**

- krok „mám prázdný košík“ kontroloval jen to, že na stránce chybí tlačítko pro odebrání položky. Neprázdný košík prošel,
- krok s vložením do košíku čekal jen na odpověď serveru. Prošla i chyba 500,
- krok, který měl potvrdit zvolenou variantu zboží, hledal její název kdekoli na stránce, a tak ho našel i mimo košík.

Chyby přinášely i opravy. Agent po neúspěšném pokusu test upravil a přidal kontrolu, kterou už žádná podstrčená chyba nevyzkoušela. Ověřování pak hlásilo rozpor, i když chyba byla v testu. Od té doby jde do verdiktu jen ta verze testu, na které se podstrčené chyby opravdu zkoušely.

## Pojistka: věta proti kódu

**Jednu věc strojově poznat nejde: jestli test kontroluje právě to, co věta tvrdí.** Test může pod podstrčenou chybou zčervenat a přesto kontrolovat méně, než slibuje scénář.

Proto dostane jiný agent větu scénáře a přesně ten kód, který ji v testu kontroluje. Dvojici zařadí do jedné z pěti tříd: shoda, přísnější (kód kontroluje víc, než věta říká), slabší, jiné, nebo kontrola chybí. Když je kontrola slabší, jiná nebo chybí, test „věřit“ nedostane.

## Co s testy, které neprojdou

Dnes mají verdikt „věřit“ desítky testů. Ty, které zkouškami neprojdou, nezahazujeme. Zůstanou s verdiktem „neověřeno“ a je u nich vidět, co přesně se dokázat nepodařilo. Co s nimi dál, rozhodne tester.

## Co si z toho vzít

- Vyberte si jeden krok „Pak…“ a do odpovědi serveru, na které závisí, podstrčte chybu. V Playwrightu na to stačí třeba `page.route`, která odpověď zachytí a nahradí vlastní. My totéž děláme přes ladicí rozhraní prohlížeče (CDP Fetch).
- Nejdřív ověřte, že se podstrčená chyba na stránce opravdu projevila. Jinak test nic nedokazuje.
- Sledujte, na kterém řádku test zčervená. Na kontrole té věty: test ji hlídá. O krok dál na vypršelém čase, nebo vůbec: máte kontrolu, která jen vypadá jako kontrola.
- Zkuste i neškodnou změnu, třeba jiný text kolem hodnoty. Na ní test spadnout nesmí.

Navazuje na:

- [Testy píše AI. Ne každé zelené fajfce se dá věřit](https://www.etnetera.cz/blog/testy-pise-ai-ne-kazde-zelene-fajfce-se-da-verit)
- [QA Brain: z wiki, kterou nikdo nečetl, jsme udělali pravidla pro testery i AI](/cs/articles/qa-brain)
