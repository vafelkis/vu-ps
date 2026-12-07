#ifndef SARASAS_H
#define SARASAS_H

typedef struct Mazgas {
    int duomuo;
    struct Mazgas *kitas;
} Mazgas;

int prideti(Mazgas **pradzia, int reiksme);
void spausdinti(Mazgas *pradzia);
void suspausti(Mazgas **pradzia);
void atlaisvinti(Mazgas **pradzia);

#endif
