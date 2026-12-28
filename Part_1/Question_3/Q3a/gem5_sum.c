#include <stdio.h>
#include <stdlib.h>
#include <limits.h>

int main(int argc, char *argv[])
{
    /* Check whether an input argument was provided */
    if (argc != 2)
        return 1;

    /* Convert the command-line argument into an integer */
    char *end;
    long N = strtol(argv[1], &end, 10);

    /* Validate the input */
    if (*end != '\0' || N < 1 || N > INT_MAX)
        return 1;

    /* Initialize the accumulator */
    long long sum = 0;

    /* Calculate the sum of integers from 1 to N */
    for (long i = 1; i <= N; i++)
        sum += i;

    /* Display the result */
    printf("%lld\n", sum);

    return 0;
}