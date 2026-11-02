// Q6. Write a C program to create a process chain P1 -> P2 -> P3.
// P1 creates P2, P2 creates P3, and P3 executes another program.

#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

int main() {
    pid_t p2 = fork();  // P1 creates P2

    if (p2 == 0) {
        // P2 prints its process details
        printf("P2 PID: %d, PPID: %d\n", getpid(), getppid());

        pid_t p3 = fork();  // P2 creates P3

        if (p3 == 0) {
            // P3 executes the date command
            printf("P3 executing date command:\n");
            execlp("date", "date", NULL);

            perror("exec");  // Runs only if exec fails
        }
        else if (p3 > 0) {
            waitpid(p3, NULL, 0);  // P2 waits for P3
            printf("P2: P3 completed.\n");
        }
    }
    else if (p2 > 0) {
        // P1 waits for P2 to finish
        printf("P1 PID: %d, Child PID: %d\n", getpid(), p2);

        waitpid(p2, NULL, 0);
        printf("P1: P2 completed.\n");
    }

    return 0;
}
