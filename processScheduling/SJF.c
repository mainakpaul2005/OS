#include <stdio.h>

#define MAX 100

typedef struct {
    int pid, at, bt, ct, tat, wt, done;
} Process;

int main(void) {
    Process p[MAX] = {0};
    int n, time = 0, completed = 0;
    float avgWT = 0, avgTAT = 0;

    // Read the number of processes
    printf("Enter number of processes: ");
    scanf("%d", &n);

    if (n < 1 || n > MAX) {
        printf("Invalid number of processes.\n");
        return 1;
    }

    // Read process arrival and burst times
    for (int i = 0; i < n; i++) {
        p[i].pid = i + 1;
        printf("Enter AT and BT for P%d: ", i + 1);
        scanf("%d%d", &p[i].at, &p[i].bt);

        if (p[i].at < 0 || p[i].bt <= 0) {
            printf("Invalid arrival or burst time.\n");
            return 1;
        }
    }

    // Continue until all processes have completed
    while (completed < n) {
        int idx = -1;

        // Find the shortest burst time among arrived processes
        // Ignore processes that have already completed
        for (int i = 0; i < n; i++) {
            if (!p[i].done && p[i].at <= time) {
                if (idx == -1 ||
                    p[i].bt < p[idx].bt ||
                    (p[i].bt == p[idx].bt &&
                     p[i].at < p[idx].at)) {
                    idx = i;
                }
            }
        }

        // Advance time when no process is ready
        if (idx == -1) {
            time++;
            continue;
        }

        // Execute the selected process until completion
        time += p[idx].bt;
        p[idx].ct = time;

        // Calculate turnaround time and waiting time
        p[idx].tat = p[idx].ct - p[idx].at;
        p[idx].wt = p[idx].tat - p[idx].bt;

        // Mark the process as completed
        p[idx].done = 1;
        completed++;

        // Accumulate times for average calculation
        avgWT += p[idx].wt;
        avgTAT += p[idx].tat;
    }

    // Display scheduling results in process ID order
    printf("\nPID\tAT\tBT\tCT\tTAT\tWT\n");

    for (int i = 0; i < n; i++) {
        printf("P%d\t%d\t%d\t%d\t%d\t%d\n",
               p[i].pid, p[i].at, p[i].bt,
               p[i].ct, p[i].tat, p[i].wt);
    }

    // Display average waiting and turnaround times
    printf("\nAverage Waiting Time = %.2f\n", avgWT / n);
    printf("Average Turnaround Time = %.2f\n", avgTAT / n);

    return 0;
}
