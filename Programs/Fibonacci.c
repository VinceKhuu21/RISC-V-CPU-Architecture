//Nothing special here, just normal C code
#include "inputs.h"
int fibonacci(int n) {
    int a = 0;
    int b = 1;

    for (int i = 0; i < n; i++) {
        int temp = a + b;
        a = b;
        b = temp;
    }

    return a;
}

int main(void) {
    return fibonacci(INPUT);
}