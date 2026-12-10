#include <stdio.h>
#include <stdlib.h>
#include "sarasas.h"

int main(void)
{
    Mazgas *pradzia = NULL;
    int kiekis;
    int skaicius;

    printf("Iveskite elementu kieki: ");
    scanf("%d", &kiekis);

    for (int i = 0; i < kiekis; i++)
    {
        printf("Iveskite %d elementa: ", i + 1);
        scanf("%d", &skaicius);
        prideti(&pradzia, skaicius);
    }

    printf("\nSarasas (atvirkstine ivedimo tvarka):\n");
    spausdinti(pradzia);
    suspausti(&pradzia);
    printf("\n\nSuspaustas sarasas:\n");
    spausdinti(pradzia);
    atlaisvinti(pradzia);
    pradzia = NULL;
    return EXIT_SUCCESS;
}
