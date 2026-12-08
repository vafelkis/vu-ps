
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define MAX 200

typedef struct {
    double x1, x2;
    int klase;
} Taskas;

typedef struct {
    double w1, w2, b, tikslumas;
} Modelis;

Taskas duomenys[MAX];
int kiekis = 0;

int prognoze(double x1, double x2, Modelis m) {
    return m.w1 * x1 + m.w2 * x2 + m.b >= 0;
}

double apskaiciuoti_tiksluma(Modelis m) {
    int teisingi = 0;
    for (int i = 0; i < kiekis; i++)
        if (prognoze(duomenys[i].x1, duomenys[i].x2, m) == duomenys[i].klase)
            teisingi++;
    return (double)teisingi / kiekis;
}

double atsitiktinis(double min, double max) {
    return min + (double)rand() / RAND_MAX * (max - min);
}

double map_x(double x) {
    return 80 + x / 7.0 * 720;
}

double map_y(double y) {
    return 550 - y / 3.0 * 480;
}

void klasifikacijos_grafikas(Modelis m) {
    FILE *f = fopen("klasifikacija.svg", "w");
    if (!f) return;

    fprintf(f, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"900\" height=\"650\">\n");
    fprintf(f, "<rect width=\"900\" height=\"650\" fill=\"white\"/>\n");
    fprintf(f, "<text x=\"450\" y=\"30\" text-anchor=\"middle\" font-size=\"22\">Iris klasifikacija perceptronu</text>\n");

    for (int i = 0; i < 180; i++) {
        for (int j = 0; j < 120; j++) {
            double x = i * 7.0 / 180;
            double y = j * 3.0 / 120;
            int klase = prognoze(x, y, m);
            fprintf(f, "<rect x=\"%.2f\" y=\"%.2f\" width=\"4.1\" height=\"4.1\" fill=\"%s\"/>\n",
                    80 + i * 4, 70 + (119 - j) * 4,
                    klase ? "#d9f2d9" : "#d6e8ff");
        }
    }

    fprintf(f, "<rect x=\"80\" y=\"70\" width=\"720\" height=\"480\" fill=\"none\" stroke=\"black\"/>\n");

    for (int i = 0; i <= 7; i++) {
        double x = map_x(i);
        fprintf(f, "<line x1=\"%.2f\" y1=\"70\" x2=\"%.2f\" y2=\"550\" stroke=\"#cccccc\"/>\n", x, x);
        fprintf(f, "<text x=\"%.2f\" y=\"570\" text-anchor=\"middle\" font-size=\"12\">%d</text>\n", x, i);
    }

    for (int i = 0; i <= 3; i++) {
        double y = map_y(i);
        fprintf(f, "<line x1=\"80\" y1=\"%.2f\" x2=\"800\" y2=\"%.2f\" stroke=\"#cccccc\"/>\n", y, y);
        fprintf(f, "<text x=\"65\" y=\"%.2f\" text-anchor=\"end\" font-size=\"12\">%d</text>\n", y + 4, i);
    }

    if (fabs(m.w2) > 1e-10) {
        double y1 = -(m.w1 * 0 + m.b) / m.w2;
        double y2 = -(m.w1 * 7 + m.b) / m.w2;

        if (y1 >= 0 && y1 <= 3 && y2 >= 0 && y2 <= 3) {
            fprintf(f, "<line x1=\"%.2f\" y1=\"%.2f\" x2=\"%.2f\" y2=\"%.2f\" stroke=\"black\" stroke-width=\"3\"/>\n",
                    map_x(0), map_y(y1), map_x(7), map_y(y2));
        } else {
            double points_x[4], points_y[4];
            int n = 0;

            if (y1 >= 0 && y1 <= 3) {
                points_x[n] = 0;
                points_y[n++] = y1;
            }
            if (y2 >= 0 && y2 <= 3) {
                points_x[n] = 7;
                points_y[n++] = y2;
            }
            if (fabs(m.w1) > 1e-10) {
                double x = -(m.w2 * 0 + m.b) / m.w1;
                if (x >= 0 && x <= 7 && n < 4) {
                    points_x[n] = x;
                    points_y[n++] = 0;
                }
                x = -(m.w2 * 3 + m.b) / m.w1;
                if (x >= 0 && x <= 7 && n < 4) {
                    points_x[n] = x;
                    points_y[n++] = 3;
                }
            }
            if (n >= 2)
                fprintf(f, "<line x1=\"%.2f\" y1=\"%.2f\" x2=\"%.2f\" y2=\"%.2f\" stroke=\"black\" stroke-width=\"3\"/>\n",
                        map_x(points_x[0]), map_y(points_y[0]),
                        map_x(points_x[1]), map_y(points_y[1]));
        }
    } else if (fabs(m.w1) > 1e-10) {
        double x = -m.b / m.w1;
        if (x >= 0 && x <= 7)
            fprintf(f, "<line x1=\"%.2f\" y1=\"70\" x2=\"%.2f\" y2=\"550\" stroke=\"black\" stroke-width=\"3\"/>\n", map_x(x), map_x(x));
    }

    for (int i = 0; i < kiekis; i++) {
        double x = map_x(duomenys[i].x1);
        double y = map_y(duomenys[i].x2);
        int p = prognoze(duomenys[i].x1, duomenys[i].x2, m);

        if (duomenys[i].klase == 1)
            fprintf(f, "<polygon points=\"%.2f,%.2f %.2f,%.2f %.2f,%.2f\" fill=\"green\" stroke=\"black\"/>\n",
                    x, y - 6, x - 6, y + 5, x + 6, y + 5);
        else
            fprintf(f, "<circle cx=\"%.2f\" cy=\"%.2f\" r=\"5\" fill=\"blue\" stroke=\"black\"/>\n", x, y);

        if (p != duomenys[i].klase)
            fprintf(f, "<circle cx=\"%.2f\" cy=\"%.2f\" r=\"10\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n", x, y);
    }

    fprintf(f, "<text x=\"440\" y=\"610\" text-anchor=\"middle\" font-size=\"15\">Žiedlapio ilgis (cm)</text>\n");
    fprintf(f, "<text x=\"20\" y=\"310\" text-anchor=\"middle\" font-size=\"15\" transform=\"rotate(-90 20 310)\">Žiedlapio plotis (cm)</text>\n");
    fprintf(f, "</svg>");
    fclose(f);
}

void tikslumo_grafikas(double rezultatai[]) {
    FILE *f = fopen("tikslumas.svg", "w");
    if (!f) return;

    int x[] = {150, 400, 650};
    int n[] = {100, 1000, 10000};

    fprintf(f, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"800\" height=\"500\">\n");
    fprintf(f, "<rect width=\"800\" height=\"500\" fill=\"white\"/>\n");
    fprintf(f, "<text x=\"400\" y=\"30\" text-anchor=\"middle\" font-size=\"22\">Monte Karlo tikslumo palyginimas</text>\n");

    for (int i = 0; i <= 10; i++) {
        int y = 400 - i * 32;
        fprintf(f, "<line x1=\"100\" y1=\"%d\" x2=\"720\" y2=\"%d\" stroke=\"#cccccc\"/>\n", y, y);
        fprintf(f, "<text x=\"85\" y=\"%d\" text-anchor=\"end\" font-size=\"12\">%d%%</text>\n", y + 4, i * 10);
    }

    fprintf(f, "<line x1=\"100\" y1=\"80\" x2=\"100\" y2=\"400\" stroke=\"black\"/>\n");
    fprintf(f, "<line x1=\"100\" y1=\"400\" x2=\"720\" y2=\"400\" stroke=\"black\"/>\n");

    for (int i = 0; i < 3; i++) {
        int y = 400 - (int)(rezultatai[i] * 320);
        fprintf(f, "<circle cx=\"%d\" cy=\"%d\" r=\"7\" fill=\"blue\"/>\n", x[i], y);
        fprintf(f, "<text x=\"%d\" y=\"%d\" text-anchor=\"middle\" font-size=\"14\">%.2f%%</text>\n", x[i], y - 15, rezultatai[i] * 100);
        fprintf(f, "<text x=\"%d\" y=\"425\" text-anchor=\"middle\" font-size=\"14\">%d</text>\n", x[i], n[i]);
        if (i < 2) {
            int y2 = 400 - (int)(rezultatai[i + 1] * 320);
            fprintf(f, "<line x1=\"%d\" y1=\"%d\" x2=\"%d\" y2=\"%d\" stroke=\"blue\" stroke-width=\"2\"/>\n", x[i], y, x[i + 1], y2);
        }
    }

    fprintf(f, "<text x=\"410\" y=\"465\" text-anchor=\"middle\" font-size=\"15\">Iteracijų skaičius</text>\n");
    fprintf(f, "</svg>");
    fclose(f);
}

int main() {
    srand(42);

    FILE *f = fopen("Iris.csv", "r");
    if (!f) {
        printf("Nepavyko atidaryti Iris.csv\n");
        return 1;
    }

    char eilute[256];
    fgets(eilute, sizeof(eilute), f);

    while (fgets(eilute, sizeof(eilute), f) && kiekis < MAX) {
        int id;
        double s1, s2, p1, p2;
        char rusis[100];

        if (sscanf(eilute, "%d,%lf,%lf,%lf,%lf,%99[^\r\n]", &id, &s1, &s2, &p1, &p2, rusis) != 6)
            continue;

        duomenys[kiekis].x1 = p1;
        duomenys[kiekis].x2 = p2;
        duomenys[kiekis].klase = strstr(rusis, "setosa") != NULL;
        kiekis++;
    }
    fclose(f);

    if (kiekis == 0) {
        printf("Duomenų nerasta.\n");
        return 1;
    }

    printf("Nuskaityta duomenų: %d\n", kiekis);

    Modelis geriausias = {0, 0, -1, -1};
    int iteracijos[] = {100, 1000, 10000};
    double rezultatai[3];

    for (int i = 1; i <= 10000; i++) {
        Modelis dabartinis;
        dabartinis.w1 = atsitiktinis(-10, 10);
        dabartinis.w2 = atsitiktinis(-10, 10);
        dabartinis.b = atsitiktinis(-10, 10);
        dabartinis.tikslumas = apskaiciuoti_tiksluma(dabartinis);

        if (dabartinis.tikslumas > geriausias.tikslumas)
            geriausias = dabartinis;

        for (int j = 0; j < 3; j++) {
            if (i == iteracijos[j]) {
                rezultatai[j] = geriausias.tikslumas;
                printf("\nIteracijos: %d\n", i);
                printf("w1 = %.4f, w2 = %.4f, b = %.4f\n", geriausias.w1, geriausias.w2, geriausias.b);
                printf("Tikslumas: %.2f%%\n", geriausias.tikslumas * 100);
                printf("Klaidos: %d\n", (int)round((1 - geriausias.tikslumas) * kiekis));
            }
        }
    }

    printf("\nGeriausi parametrai:\n");
    printf("w1 = %.4f\nw2 = %.4f\nb = %.4f\n", geriausias.w1, geriausias.w2, geriausias.b);
    printf("Lygtis: z = %.4fx1 + %.4fx2 + %.4f\n", geriausias.w1, geriausias.w2, geriausias.b);
    printf("Tikslumas: %.2f%%\n", geriausias.tikslumas * 100);

    klasifikacijos_grafikas(geriausias);
    tikslumo_grafikas(rezultatai);

    printf("\nSukurti grafikai:\nklasifikacija.svg\ntikslumas.svg\n");
    return 0;
}
