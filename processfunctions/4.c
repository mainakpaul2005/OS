// Q4. Write a C program to create two child processes
// and make the parent wait until both children terminate.

#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

int main() {
    pid_t p1 = fork();  // Create first child

    if (p1 == 0) {
        printf("Child 1 PID: %d\n", getpid());
        return 0;  // Terminate first child
    }
    else if (p1 > 0) {
        pid_t p2 = fork();  // Create second child

        if (p2 == 0) {
            printf("Child 2 PID: %d\n", getpid());
            return 0;  // Terminate second child
        }
        else if (p2 > 0) {
            waitpid(p1, NULL, 0);  // Wait for first child
            waitpid(p2, NULL, 0);  // Wait for second child

            printf("Parent: Both children finished.\n");
        }
    }

    return 0;
}
