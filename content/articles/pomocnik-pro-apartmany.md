---
title: "Pomocník pro apartmány: čtyři pojistky, aby se chyba AI nedostala k hostovi"
slug: pomocnik-pro-apartmany
date: 2027-01-19
lang: cs
type: own
category: personal
excerpt: "Pomocník mi chystá odpovědi hostům, faktury a kódy ke dveřím a AI v něm se občas splete. Popisuju čtyři vrstvy pojistek, které chybu zastaví dřív, než dojde k hostovi, i to, kdy pojistky samy škodily."
status: draft
tags: [AI v malém byznysu, automatizace, ubytování, kontrola kvality]
---

> **❓ Ověřit (autor), před publikací smazat:**
> 1. Smí se veřejně psát, že návrhy odpovědí hostům píše AI? Post z 24. 11. AI nezmiňoval, post z 19. 1. už ano.
> 2. Jméno Jarvis veřejně ok? V textu je jen jako název aplikace, pomocník se jinak jmenuje „pomocník“.
> 3. „Znovu připravit“ jsem v kódu našel u zpráv z WhatsAppu a u e-mailů. Platí i pro Booking a ostatní typy karet? Text proto mluví jen o zprávách.
> 4. Příklady chyb (šest lidí místo čtyř, domyšlený hotel, nabídka na obsazený termín) jsou z facebookových poptávek z 19. 11. Smí ven v téhle anonymní podobě?
> 5. Návrh k odsouhlasení: v checklistu u bodu 2 je nově varianta bez programování („nechte AI psát text s prázdnými místy na částky a ty doplňte z ceníku“). Souhlasíš s ní? Ve zdrojích není, je to rada pro čtenáře.
> 6. Kdo dělá kontrolu ve vrstvě 2: program, AI, nebo obojí (třeba částky program a tvrzení AI)? Čtenář to z textu nepoznal. Napiš a doplním to do první věty sekce.
> 7. Proč návrh do WhatsAppu starší než 30 minut při odeslání selhal? Z textu to nevyplývá, proto jsem číslo vypustil. Jméno Jarvis jsem po čtenářském testu z textu vypustil také (k otázce 2).

Pod mým [listopadovým příspěvkem](https://www.linkedin.com/feed/update/urn:li:activity:7530904728319430656/) o pomocníkovi pro apartmány padla otázka: jak často se plete?

Krátká odpověď: občas ano. Většinu návrhů schválím tak, jak jsou, a žádná chybná cena, termín ani údaj se zatím k hostovi nedostal. Zastaví ji čtyři vrstvy pojistek a moje kliknutí je až ta poslední.

## Co pomocník dělá

Apartmány v Krkonoších vedu sám, bez zaměstnanců, vedle práce v QA. Pomocník je program, který běží na mém počítači. Čte poštu, zprávy z Bookingu a WhatsAppu, rezervační systém a zámky a chystá z toho úkoly: odpověď hostovi, fakturu, kód ke dveřím, připomínku doplatku.

Každý úkol mi přijde jako karta do aplikace v telefonu. Karta nese číslo rezervace, takže všechno k jednomu pobytu vidím pohromadě. Otevřu ji přes celou obrazovku, přečtu si návrh a rozhodnu: odeslat, upravit, nebo zamítnout. **Nic neodejde, dokud to neodkliknu.**

Návrhy píše AI. A ta se občas splete.

## Jak se plete

Pár skutečných příkladů z listopadu, všechny z poptávek ve facebookových skupinách:

- U jedné poptávky návrh počítal se šesti lidmi, přitom psali o čtyřech.
- Do jiné doplnil požadavek na hotel, o kterém autor poptávky nic nenapsal.
- Nabídka připravená podle volna z jednoho dne neplatila o dva dny později. Při novém čtení rezervačního systému nebyl na celý termín volný žádný apartmán.

Ani jedno se nedostalo ven. Na takových případech je ale vidět, že spoléhat jen na to, že si chyby všimnu já, nestačí. **Večer v telefonu, po práci, přehlédnout šestku místo čtyřky je snadné.** Proto má pomocník pojistky ve vrstvách.

## Vrstva 1: ceny počítá program

AI do odpovědí ceny nepočítá. Spočítá je program z ceníku a rezervačního systému a AI je jen převezme do textu. Na součty v e-mailech, jako je záloha, poplatek za psa nebo doplatek, má program vlastní kalkulačku. Částka, kterou kalkulačka nespočítala, v návrhu neprojde.

Kalkulačka je schválně opatrná. Číslo „24.435“ bez „Kč“ odmítne, protože z něj nejde poznat, jestli jde o čtyřiadvacet tisíc, nebo o desetinné číslo.

## Vrstva 2: kontrola hotového návrhu

Hotový návrh projde automatickou kontrolou. Částky v textu porovná s tím, co program spočítal, a tvrzení s podklady: termín, počet osob, co host skutečně napsal. Když něco nesedí, stojí to na kartě dřív, než ji otevřu, třeba „termín nesedí“ nebo „chybí cena z programu“.

Návrh, který kontrolou neprošel, se nezahodí. Uvidím ho s výstrahou, ale v téhle podobě ho odeslat nejde. U zpráv si pak jedním ťuknutím nechám připravit nový. Stejnou kontrolou projde i text, který upravím sám nebo si ho nechám přepsat v chatu.

## Vrstva 3: podklady se před odesláním načtou znovu

Mezi přípravou návrhu a mým kliknutím můžou uběhnout hodiny. Host mezitím změní rezervaci, někdo jiný zabere termín, změní se kód ke dveřím.

Proto program při odeslání znovu načte rezervaci, ceny a volno, u WhatsAppu i kód ke dveřím. Když je všechno stejné, zpráva odejde. Když se něco změnilo, odeslání se zastaví a návrh je potřeba připravit znovu. Host tak nedostane odpověď ke staré rezervaci.

## Vrstva 4: já

Až potom jsem na řadě já. Čtu návrh, který už prošel výpočtem, kontrolou a čerstvými podklady. Hlídám věci, které v podkladech nejsou, třeba že jsme se s hostem mezitím domluvili po telefonu.

## Pojistky, které škodily

Každá pojistka je místo, kde se může zaseknout i správný návrh. V listopadu se mi to stalo několikrát:

- Návrhy se součty padaly na „cena bez doloženého výpočtu“ a nešly odeslat, dokud e-maily neuměly použít kalkulačku.
- Text přepsaný v chatu kontrola nepřečetla znovu a odeslání skončilo nesrozumitelným „NEODESLÁNO“. Dnes kontrolou projde každá verze a na kartě stojí skutečný důvod zamítnutí.
- Starší návrh zprávy do WhatsAppu při odeslání tiše selhal.
- Návrh zamítnutý kontrolou dřív zmizel i s textem.
- Host napsal a návrh odpovědi nevznikl. Dnes mi po 15 minutách bez návrhu přijde naléhavé upozornění.

Chybný údaj se tím k hostovi nedostal, ale v těchhle případech host čekal na odpověď déle, než měl. I to je chyba, jen méně vidět. **U pojistek proto testuju obě strany: že zastaví špatný návrh a že pustí dobrý.**

## Co si z toho vzít

Pokud si chcete nechat od AI psát odpovědi zákazníkům, tohle se mi osvědčilo:

1. **Čísla nenechávejte na AI.** Ať je spočítá program nebo tabulka a AI je jen přepíše do textu.
2. **Každá částka v textu musí sedět s výpočtem.** Pokud programujete, nechte text porovnat program. Pokud ne, nechte AI psát text s prázdnými místy na částky a doplňte je z ceníku sami.
3. **Před odesláním načtěte podklady znovu.** Návrh z rána nemusí odpoledne platit.
4. **Poslední slovo má člověk** a na kartě vidí, proč je něco špatně.
5. **Testujte i pojistky.** Pojistka, která blokuje i dobré návrhy, svádí k tomu ji obcházet.

Takže na otázku z listopadu: plete se, ale chyby se zastaví dřív, než dojdou k hostovi. Část zastaví program, zbytek já.

Související: [listopadový příspěvek na LinkedInu](https://www.linkedin.com/feed/update/urn:li:activity:7530904728319430656/), [GEO pro malé ubytování: co o mých apartmánech říkají ChatGPT a Gemini](/cs/articles/geo-male-ubytovani)
