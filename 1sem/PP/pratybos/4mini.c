#include <stdio.h>
#include <stdlib.h>
#include "sarasas.h"
int prideti(Mazgas **pradzia, int reiksme)
{
    Mazgas *naujas = malloc(sizeof(Mazgas));
    if (naujas == NULL)
    {
        return 0;
    }
    naujas->duomuo = reiksme;
    naujas->kitas = NULL;
    if (*pradzia == NULL)
    {
        *pradzia = naujas;
    }
    else
    {
        Mazgas *dabartinis = *pradzia;
        while (dabartinis->kitas != NULL)
        {
            dabartinis = dabartinis->kitas;
        }
        dabartinis->kitas = naujas;
    }
    return 1;
}
void spausdinti(Mazgas *pradzia)
{
    Mazgas *dabartinis = pradzia;
    while (dabartinis != NULL)
    {
        printf("%d -> ", dabartinis->duomuo);
        dabartinis = dabartinis->kitas;
    }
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
void atlaisvinti(Mazgas **pradzia)
{
    Mazgas *dabartinis = *pradzia;
    while (dabartinis != NULL)
    {
        Mazgas *trinti = dabartinis;
        dabartinis = dabartinis->kitas;
        free(trinti);
    }
    *pradzia = NULL;
}
