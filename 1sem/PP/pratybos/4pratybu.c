#include <stdio.h>
#include "sarasas.h"
int main(void)
{
    Mazgas *pradzia = NULL;
    int kiekis;
    int skaicius;
    printf("Iveskite elementu kieki: ");
    if (scanf("%d", &kiekis) != 1 || kiekis < 0)
    {
        printf("Neteisingas kiekis!\n");
        return 1;
    }
    for (int i = 0; i < kiekis; i++)
    {
        printf("Iveskite %d elementa: ", i + 1);
        if (scanf("%d", &skaicius) != 1)
        {
            printf("Neteisingas skaicius!\n");
            atlaisvinti(&pradzia);
            return 1;
        }
        if (!prideti(&pradzia, skaicius))
        {
            printf("Nepavyko paskirti atminties!\n");
            atlaisvinti(&pradzia);
            return 1;
        }
    }
    printf("\nPradinis sarasas:\n");
    spausdinti(pradzia);
    suspausti(&pradzia);
    printf("\nSuspaustas sarasas:\n");
    spausdinti(pradzia);
    atlaisvinti(&pradzia);
    return 0;
}
