#include "inputs.h"
int main(void) {
    //Intellisense hates it when INPUT is just left hanging like this even though makefile supplies a #DEFINE, which is why i put that stuff above
    volatile unsigned int a = INPUT;
    volatile unsigned int b = INPUT2;
    //(24, 12)
    if (a == 0) return b;
    if (b == 0) return a;

    while (a != b) {
        if (a > b) {
            a -= b;
        } else {
            b -= a;
        }
    }

    return a;
}