// Q. Create a child process to execute another program using execl()
// while the parent executes its own code.

#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

int main() {
    pid_t pid = fork();  // Create child process

    if (pid == 0) {
        // Child executes the ls command using execl()
        printf("Child executing ls command\n");
        execl("/bin/ls", "ls", NULL);

        perror("execl");  // Runs only if execl fails
    }
    else if (pid > 0) {
        // Parent executes its own code
        printf("Parent process executing\n");

        wait(NULL);  // Wait for child to finish

        printf("Parent process completed\n");
    }
    else {
        perror("fork");  // Handle fork failure
    }

    return 0;
}
