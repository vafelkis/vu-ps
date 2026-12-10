#include <stdio.h>
#include <stdlib.h>
#include "sarasas.h"

void prideti(Mazgas **pradzia, int reiksme)
{
    Mazgas *naujas = malloc(sizeof *naujas);
    naujas->duomuo = reiksme;
    naujas->kitas = *pradzia;
    *pradzia = naujas;
}

void spausdinti(Mazgas *pradzia)
{
    for (Mazgas *dabartinis = pradzia; dabartinis != NULL; dabartinis = dabartinis->kitas)
        printf("%d -> ", dabartinis->duomuo);
    printf("NULL");
}

void suspausti(Mazgas **pradzia)
{
    Mazgas *dabartinis = *pradzia;
    while (dabartinis != NULL && dabartinis->kitas != NULL)
    {
        if (dabartinis->duomuo == dabartinis->kitas->duomuo)
        {
            Mazgas *trinti = dabartinis->kitas;
            dabartinis->kitas = trinti->kitas;
            free(trinti);
        }
        else
        {
            dabartinis = dabartinis->kitas;
        }
    }
}

void atlaisvinti(Mazgas *pradzia)
{
    while (pradzia != NULL)
    {
        Mazgas *trinti = pradzia;
        pradzia = pradzia->kitas;
        free(trinti);
    }
}
