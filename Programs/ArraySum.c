#include "inputs.h"
int main(void) {
    volatile int arr[32];
    int n = INPUT;
    int sum = 0;

    for (int i = 0; i < n; i++) {
        arr[i] = i + 1;
    }

    for (int i = 0; i < n; i++) {
        sum += arr[i];
    }

    return sum;
}