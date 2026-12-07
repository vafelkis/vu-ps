
#include <stdio.h>
#include <stdlib.h>
#define DYDIS 10

struct PaprastasMasyvas {
    int skaiciai[DYDIS];
};
struct DinaminisMasyvas {
    int *skaiciai;
};
void uzpildytiPaprasta(int *masyvas) {
    for (int i = 0; i < DYDIS; i++) {
        masyvas[i] = i + 1;
    }
}
void uzpildytiDinamini(int masyvas[]) {
    for (int i = 0; i < DYDIS; i++) {
        masyvas[i] = i + 1;
    }
}
void paskirtiIrUzpildyti(struct DinaminisMasyvas *masyvas) {
    masyvas->skaiciai = malloc(DYDIS * sizeof(int));
    for (int i = 0; i < DYDIS; i++) {
        masyvas->skaiciai[i] = i + 1;
    }
}
int main() {
    struct PaprastasMasyvas pirmas;
    uzpildytiPaprasta(pirmas.skaiciai);
    printf("1. Paprastas masyvas:\n");
    for (int i = 0; i < DYDIS; i++) {
        printf("%d ", pirmas.skaiciai[i]);
    }
    printf("\n");
    struct DinaminisMasyvas antras;
    antras.skaiciai = malloc(DYDIS * sizeof(int));
    uzpildytiDinamini(antras.skaiciai);
    printf("2. Dinaminis masyvas:\n");
    for (int i = 0; i < DYDIS; i++) {
        printf("%d ", antras.skaiciai[i]);
    }
    printf("\n");
    struct DinaminisMasyvas trecias;
    paskirtiIrUzpildyti(&trecias);
    printf("3. Dinaminis masyvas funkcijoj:\n");
    for (int i = 0; i < DYDIS; i++) {
        printf("%d ", trecias.skaiciai[i]);
    }
    printf("\n");
    free(antras.skaiciai);
    free(trecias.skaiciai);
    return 0;
}
