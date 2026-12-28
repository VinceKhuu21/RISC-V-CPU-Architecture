#include "inputs.h"
int main(void) {
    volatile int arr[32];
    int n = INPUT;

    for (int i = 0; i < n; i++) {
        arr[i] = n - i;
    }

    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < n - i - 1; j++) {
            if (arr[j] > arr[j + 1]) {
                int temp = arr[j];
                arr[j] = arr[j + 1];
                arr[j + 1] = temp;
            }
        }
    }

    //Verification
    for (int i = 0; i < n; i++) {
        if (arr[i] != i + 1)
            return 0;
    }

    return 1;
}