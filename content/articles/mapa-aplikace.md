---
title: "Mapa aplikace: co na webu je, co chybí a co je za přihlášením"
slug: mapa-aplikace
date: 2026-12-08
lang: cs
type: own
category: qa-ai
excerpt: "Než tester napíše první test, potřebuje vědět, co web vůbec umí. Mapa aplikace v QA Control Center rozloží web na funkce a tester z nich vybere, co se bude testovat."
status: published
tags: [AI-driven QA, mapa aplikace, test design, QA Control Center]
---

Než tester napíše první test, musí vědět, co na webu vůbec je. Na novém projektu to obvykle znamená proklikat web a sepsat si do tabulky, co kde je. Mapa aplikace v QA Control Center projde web za něj, rozloží ho na funkce a tester pak rozhoduje, které z nich se budou testovat. **Na webu, kde jsme ji měřili, našla 23 z 27 funkcí, které by tam chtěl vidět tester.**

*QA Control Center je systém, který stavím v Etnetera Core. Ze zadání vzniknou scénáře a z nich testy v Playwrightu (nástroj na automatické testy webu), AI navrhuje a tester rozhoduje. Víc v článku [Testy píše AI. Ne každé zelené fajfce se dá věřit](https://www.etnetera.cz/blog/testy-pise-ai-ne-kazde-zelene-fajfce-se-da-verit).*

## Seznam stránek nestačil

Dnešní mapa ukazuje funkce, třeba „Filtrovat“ na výpisu kategorie. První verze ukazovala jen stránky: prošla odkazy a seskupila je podle adres. Vyšly z toho položky typu „Katalog“ s desítkami podstránek.

Katalog je ale jen složka. Tester v něm testuje chování: vyhledat, filtrovat, seřadit, přidat do košíku. Vyhledávání, které nemá vlastní odkaz, v mapě chybělo úplně.

Když tester z takové položky založil testovací plán, šel do něj jen název skupiny a pár adres. Co přesně testovat, si musela domyslet AI. Ta z plánu navrhuje akceptační kritéria, tedy podmínky, kdy funkce funguje správně, a scénáře. Ty pak neodpovídaly skutečné stránce.

## Funkce místo adres: sloveso a místo

Samotné procházení webu běží bez AI. Mapa jde po odkazech a stránky se stejnou stavbou hlavního obsahu seskupí do šablony, tedy typu stránky. Všechny detaily produktu tvoří jednu šablonu, všechny výpisy kategorie druhou. Na měřeném webu prošla 120 stránek zhruba za tři minuty.

Na jedné stránce z každé šablony mapa posbírá ovládací prvky a podle toho, co dělají, z nich složí funkce. Každá má sloveso a místo, třeba „Přidat do košíku“ na detailu produktu.

Ceny, názvy ani bannery do šablony nepatří, mapa sleduje jen stavbu stránky. Dva průchody po sobě proto dají stejnou mapu, i když se mezitím změní nabídka. Na živém webu to tak opravdu vyšlo a bez téhle shody by mapa do provozu nešla.

## Mapa ukáže i to, co chybí

Mapa pro e-shop počítá s tím, co e-shop obvykle mívá: vyhledávání, výpis, filtr, detail, košík, pokladnu nebo účet. Každá funkce dostane jeden ze stavů:

- nalezeno,
- očekáváno, ale nenalezeno, i s důvodem,
- za přihlášením,
- blokováno, protože web procházení té části zakazuje v souboru robots.txt, kterým říká robotům, kam nesmí.

Stav „očekáváno, ale nenalezeno“ udělá z „nevím, co nevím“ aspoň „vím, co jsem nenašel“. Když e-shopu chybí třeba košík, tester to uvidí na mapě a může se zeptat, jestli je to záměr, nebo díra v zadání. Každý stav, který není zelený, má u sebe důvod a navrženou akci.

## Tester vybírá, co se bude testovat

U každé funkce má tester tři možnosti: zpracovat, odložit na později, nebo přeskočit.

„Zpracovat“ založí pro funkci vlastní testovací plán. Plán dostane šablonu, vstupní adresu a nalezené ovládací prvky, takže AI při návrhu scénářů nemusí hádat, o jakou stránku jde. Když k funkci chybí zadání, návrh se naslepo nespustí a tester dostane výzvu, aby zadání doplnil.

Na pravidla, limity, ukládání dat a oprávnění mapa neodpoví. Takový dotaz čeká přímo u funkce a odpoví na něj tester, projektový manažer nebo vývojář, až na to bude čas.

## Na ostrém webu nic neodesílá

Mapa může běžet i proti produkci klienta, proto má pevná pravidla:

- Akci, která by něco změnila, třeba odeslání formuláře, si jen zapíše. Nikdy ji neprovede.
- Soubor robots.txt ve výchozím nastavení respektuje. Vypnout to jde jen na vlastním testovacím prostředí.
- Když projekt označíme jako cizí produkci, mapa nepouští žádné zkušební dotazy, nepřihlašuje se a jen prochází odkazy s pauzou mezi stránkami.

**Mapa smí jen číst.**

## Co mapa zatím neumí

- Mapuje desktopovou verzi v češtině. Mobilní pohled je v mapě zatím zašedlý.
- Nevidí ovládací prvky bez vlastní adresy, třeba záložky, rozbalovací sekce nebo nabídky po najetí myší.
- Za přihlášení projde, jen když má v projektu nastavené přihlášení. Odkazy, které by odhlásily nebo měnily účet, vynechá. Z dashboardu se taková mapa zatím spustit nedá.
- Neporovná dvě mapy v čase, takže změny aplikace z ní zatím nevyčtete.
- Do požadavků k jedné funkci, třeba k filtrování, zatím přimíchá i sousední funkce ze stejné stránky. Ukázal to živý běh.

**Funkce na mapě ještě neznamená, že funguje.** Mapa ukazuje, co na webu je. Jestli to funguje, řekne až test, jehož výsledku můžeme věřit.

## Co si z toho vzít

Pokud si na projektu sepisujete, co se bude testovat, pár věcí z mapy jde použít i v tabulce:

1. Popisujte funkce slovesem a místem, „filtrovat na výpisu kategorie“. Název sekce webu testovat nejde.
2. Sepište si, co by daný typ aplikace měl mít, a hledejte, co chybí. Chybějící funkce patří do tabulky stejně jako ta nalezená.
3. U každé položky veďte stav a důvod, ne jen „pokryto“ a „nepokryto“. „Nenašel jsem“ vede k otázce na zadání, „nedostal jsem se tam“ k řešení přístupu.
4. Na produkci nic neodesílejte. Akce, které něco mění, si jen zapište a otestujte je na testovacím prostředí.

Navazuje na: [QA Brain: z wiki, kterou nikdo nečetl, jsme udělali pravidla pro testery i AI](/cs/articles/qa-brain) a [Testy píše AI. Ne každé zelené fajfce se dá věřit](https://www.etnetera.cz/blog/testy-pise-ai-ne-kazde-zelene-fajfce-se-da-verit).
