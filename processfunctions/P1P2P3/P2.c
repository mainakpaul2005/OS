// P2 creates P3 using fork() and executes P3 using exec().

#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

int main() {
    // P2 creates P3
    pid_t pid = fork();

    if (pid == 0) {
        // Execute P3 program
        execl("./P3.out", "P3.out", NULL);
        perror("execl");
    }
    else if (pid > 0) {
        printf("P2: PID = %d, PPID = %d\n",
               getpid(), getppid());
        wait(NULL);  // Wait for P3
    }
    else {
        perror("fork");
    }

    return 0;
}
