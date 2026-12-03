---
title: "Kde by chyba bolela nejvíc: jak jsme ověřovali, že AI registr rizik nevymýšlí"
slug: qa-risk-registr-rizik
date: 2026-12-15
lang: cs
type: own
category: qa-ai
excerpt: "Agent qa-risk z QA Brainu hledá místa v aplikaci, kde by chyba bolela nejvíc, a ptá se, jestli bychom se o ní dozvěděli včas. Jak jsme ověřovali, že jeho registr rizik nevymýšlí, a co zatím nefunguje."
status: draft
tags: [AI-driven QA, QA Brain, registr rizik, analýza rizik]
---

> **❓ Ověřit (autor), před publikací smazat:** (1) „Zhruba rok stará verze“ = tag v2.1.0 porovnaný s opravami za následujících 12 měsíců, sedí formulace? (2) „Co z návrhu se udělá, rozhoduje tester“ sedí? (3) Smí se veřejně říct, že registr vznikl nad klientským kódem? Dát přečíst Tereze. Týká se to i čísel 16 z 18 a druhého běhu (4 nová tvrzení, 3 ztracené nálezy). (4) Úspěšnost na opravách e-shopu (6 přesně, 3 jako scénář, 7 minuto ze 16) a tři příklady minutých druhů chyb veřejně ano? V postu nejsou. (5) Vysvětlivka u „uloženého HTML“ (kód, který aplikace uloží a ukáže dalším lidem) je doplněná kvůli čtivosti, sedí? (6) Je šest opravených z devíti tvrzení o chybě totéž šest, které agent „předpověděl přesně“ mezi šestnácti opravami? Čtenáře dvě šestky mátly. Pokud ano, stojí za to to v textu říct. (7) Byli tři nezávislí ověřovatelé u klientské aplikace lidé, nebo AI? Čtenáři „jiný model“ nezní jako nezávislé ověření. (8) Sedí další vysvětlivky doplněné kvůli čtivosti: token pro obnovu hesla (klíč, se kterým jde účtu nastavit nové heslo), stahování z adresy od uživatele (server stáhne i data, ke kterým útočník sám nemá přístup), přehnané vs. vymyšlené tvrzení a „kontroly po nasazení“ (rychlé ověření, že nová verze v provozu funguje)?

Když přebírám nový projekt, první otázka pro mě není, kolik má testů. Ptám se: kdyby se tady něco rozbilo, dozvíme se to včas? Počet testů na to neodpoví. Projekt může mít spoustu testů na místa, kde chyba nikoho nebolí, a žádný na platbu.

Na tuhle otázku jsme v Etnetera Core postavili agenta qa-risk. Je to jeden z agentů QA Brainu, společného základu pravidel a nástrojů, podle kterého u nás pracují testeři i AI. Jeho registr rizik jsme nechali ověřit nezávisle: na skutečné klientské aplikaci platilo šestnáct z osmnácti tvrzení a vymyšlené nebylo žádné.

## Hodiny na QA jsou vždycky omezené

Všechno stejně důkladně otestovat nejde, takže rozhoduje, kam hodiny na QA dát. Často se to odhaduje z hlavy a podle toho, co kde naposledy spadlo. U projektu, který z týmu nikdo nezná, chybí i to.

Agent je postavený pro dvě situace. Na zakázce, kde klient QA platí, navrhne, jak využít hodiny, které máme. Před nabídkou slouží jeho plán klientovi, který chce vědět, do čeho jde.

## Co agent potřebuje a co vrátí

Agent potřebuje zdrojový kód nebo dokumentaci, samotné testy nestačí. Bez kódu může projít testovací prostředí, ale jen se souhlasem klienta a jen čtením.

Výsledkem je registr rizik. Je to seznam míst, kde by chyba bolela nejvíc, třeba platby, přihlášení nebo objednávky. U každého místa stojí:

- co se může pokazit a jak by to dopadlo na uživatele,
- co dnes hlídá, aby se to nestalo, nebo aby se o tom někdo dozvěděl,
- kdy nejdřív bychom se o chybě dozvěděli,
- z čeho to agent vyvozuje.

Mezi „co hlídá“ patří testy na jakékoli úrovni, kontroly po nasazení, tedy rychlé ověření, že nová verze v provozu funguje, a monitoring s upozorněním. Patří sem i ruční kontroly, po kterých zůstane záznam. Agent čte, co test opravdu kontroluje, ne jak se jmenuje.

**Každé tvrzení v registru má štítek: doložené, odvozené, nebo neznámé.** Dopad na byznys zůstává návrhem, dokud ho nepotvrdí klient.

Nakonec agent navrhne, jak největší mezery zavřít v hodinách, které QA na projektu má. Oddělí přitom, co se vejde do dohodnutého rozsahu a co by bylo jeho rozšířením. Testy sám nepíše a co z návrhu se udělá, rozhoduje tester.

## Registr ověřuje vždy někdo, kdo ho nepsal

Registr rizik od AI je jen hypotéza, dokud ho někdo neověří. Ověřovatel registr nikdy neviděl. Dostal jen neutrální otázky ke kódu typu „co se stane, když…“. Byl to vždy jiný model, nebo nová konverzace bez paměti na registr.

**Open-source e-shop o rok zpátky.** Agenta jsme pustili na zhruba rok starou verzi open-source e-shopu, bez historie změn, jako posouzení před nabídkou. Ověřovatel pak každé tvrzení o chybě zkontroloval a registr porovnal s tím, co autoři e-shopu během dalšího roku opravili.

**Všech devět tvrzení, že je v kódu chyba, se potvrdilo.** Šest z nich autoři během roku opravili. Mezi nimi bylo API, které vracelo token pro obnovu hesla, tedy klíč, se kterým jde účtu nastavit nové heslo. Nebo platba kartou nesvázaná s částkou objednávky.

Když se díváme od oprav, vypadá to hůř. Za ten rok přišlo šestnáct důležitých oprav:

- šest agent předpověděl přesně,
- tři zachytil jako rizikový scénář,
- sedm minul.

Mezi minutými bylo třeba:

- stahování obsahu z adresy, kterou zadá uživatel, takže server může stáhnout i data, ke kterým útočník sám nemá přístup,
- uložené HTML, tedy kód, který aplikace uloží a pak ukáže dalším lidem,
- košík, který zůstal po odhlášení.

Tyhle druhy chyb má metoda teď v seznamu míst, kde se chyby schovávají.

**Skutečná klientská aplikace.** Tady registr ověřovali tři nezávislí ověřovatelé přímo v kódu. **Platilo šestnáct z osmnácti tvrzení. Dvě byla přehnaná, vymyšlené žádné.**

Přehnané tvrzení stojí na skutečném kódu, jen z něj vyvozuje víc, než kód dovoluje. Vymyšlené by popisovalo něco, co v kódu vůbec není.

## Co nefungovalo

Přehánění je teď hlavní věc, kterou ladíme. Na e-shopu agent ve třech případech popsal dopad silněji, než odpovídalo skutečnosti: „všichni“, „neomezeně“, nebo viditelná chyba, kterou aplikace ve skutečnosti ošetřila.

U klientské aplikace měla obě přehnaná tvrzení stejný vzorec. Agent dává známku každé pojistce, tedy kódu, který má chybu zastavit. Tady přečetl pojistku jen zčásti a ohodnotil ji, jako by viděl celou.

Do metody jsme doplnili pravidlo, že známka „chyba se sem nedostane“ vyžaduje celou pojistku v kódu, který agent opravdu přečetl. Před dokončením registru navíc agent svoje tvrzení prochází znovu. U každého tvrzení o chybě hledá, co by ho vyvrátilo, a u každé dobré známky hledá mezeru.

Druhý běh na téže aplikaci:

- opravil obě přehnaná tvrzení,
- přidal čtyři nová, všechna pravdivá,
- ztratil tři ověřená tvrzení z prvního běhu.

Žádný běh nenašel všechno. Každý zachytil asi dvě třetiny ověřených tvrzení obou běhů dohromady. Agent si proto před zápisem registru dělá mapu všech cest zákazníka a obsluhy, tedy přehled všeho, co v aplikaci dělají. Na ní je vidět, kam se ještě nedíval.

## Co zatím ověřené není

Žádný registr zatím neprošel rukama QA inženýra, který projekt zná, ani klienta, takže všechny jsou koncepty. Přitom je to v postupu povinný krok: po nezávislém ověření má tester potvrdit, jak kritická jednotlivá místa jsou.

Zpětný test na e-shopu taky měří jen chyby v kódu. Neřekne, jestli agent dobře odhadl, kdy bychom se o chybě dozvěděli. K tomu jsou potřeba skutečné testy, monitoring a proces konkrétního projektu.

## Co si z toho vzít

- Na nový projekt se ptejte, jestli byste se o chybě v důležitém místě dozvěděli včas. Počet testů na to neodpoví.
- U každého tvrzení o riziku rozlišujte, jestli je doložené, odvozené, nebo neznámé. Platí to pro AI i pro lidi.
- Registr od AI nechte ověřit někým, kdo ho nepsal a nezná jeho závěry.
- Kvalitu metody jde změřit zpětně: pusťte ji na starou verzi open-source projektu a porovnejte s tím, co autoři později opravili.

Navazuje na:

- [QA Brain: z wiki, kterou nikdo nečetl, jsme udělali pravidla pro testery i AI](/cs/articles/qa-brain)
