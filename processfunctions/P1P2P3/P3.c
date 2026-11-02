// P3 displays its process ID and parent process ID.

#include <stdio.h>
#include <unistd.h>

int main() {
    printf("P3: PID = %d, PPID = %d\n",
           getpid(), getppid());

    return 0;
}
