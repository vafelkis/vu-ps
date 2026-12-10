# Kodavimo standartas

**Autorius:** Karolis   
**Grupė:** Programų sistemos, 1 grupė  
**Programavimo kalba:** C

## 1. Programos struktūra

- Programa skirstoma į `.c` ir `.h` failus.
- Failų pavadinimai rašomi mažosiomis raidėmis.
- Pagrindinė programa rašoma `main.c` faile.
- Struktūrų aprašai ir funkcijų prototipai laikomi antraštės faile `sarasas.h`.
- Funkcijų realizacijos laikomos atskirame `.c` faile.
- Failo pradžioje rašomos bibliotekų ir projekto antraščių įtraukimo direktyvos.
- Antraštės faile naudojama apsauga nuo pakartotinio įtraukimo (`#ifndef`, `#define`, `#endif`).

## 2. Vardai

- Kintamųjų ir funkcijų pavadinimai rašomi lietuviškai, be lietuviškų raidžių.
- Pavadinimai turi trumpai nusakyti paskirtį.
- Kintamųjų ir funkcijų vardai rašomi mažosiomis raidėmis (pvz., `pradzia`, `kiekis`, `prideti`, `spausdinti`).
- Struktūrų ir vartotojo sukurtų tipų pavadinimai pradedami didžiąja raide (pvz., `Mazgas`).
- Makrokomandų pavadinimai rašomi didžiosiomis raidėmis (pvz., `SARASAS_H`).

## 3. Sintaksė ir sakinių išdėstymas

- Kodo įtraukai naudojami 4 tarpai.
- Atidaromasis riestinis skliaustas rašomas naujoje eilutėje.
- Uždarantysis riestinis skliaustas rašomas atskiroje eilutėje.
- Kiekvienas sakinys rašomas atskiroje eilutėje.
- Po kablelio ir aplink dvejetainius operatorius paliekamas vienas tarpas.
- Tarp funkcijos pavadinimo ir skliaustų tarpas nerašomas.
- Rodyklės žvaigždutė rašoma prie tipo (pvz., `Mazgas *pradzia`).
- `if`, `else`, `for` ir `while` blokai visada rašomi su riestiniais skliaustais.
- Kintamieji deklaruojami prieš juos naudojant, tinkamame programos bloke.
- Funkcijos ir atskiros loginės kodo dalys atskiriamos tuščiomis eilutėmis.

## 4. Komentarai ir pranešimai

- Komentarai rašomi naudojant `//`.
- Po komentarų simbolių paliekamas vienas tarpas.
- Komentarai rašomi prieš aiškinamą kodo dalį.
- Komentuojamos svarbesnės programos vietos, o ne kiekviena eilutė.
- Vartotojui rodomi pranešimai rašomi lietuviškai, be lietuviškų raidžių.

## 5. Atmintis ir klaidų tikrinimas

- Naudojant dinaminės atminties paskirstymą, visada tikrinama, ar atmintis buvo sėkmingai paskirta.
- Paskirta atmintis atlaisvinama naudojant `free`.
- Įvestis skaitoma naudojant `scanf`.
- Tikrinama `scanf` grąžinama reikšmė, kad būtų išvengta netinkamos įvesties.
- Įvykus klaidai, apie ją pranešama vartotojui ir, jei reikia, atlaisvinama paskirta atmintis.
- Sėkmingai baigus programą grąžinama `0`, o įvykus klaidai – `1`.