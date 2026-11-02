#include <stdio.h>

#define MAX 100

typedef struct {
    int pid, at, bt, remaining, ct, tat, wt;
} Process;

int main(void) {
    Process p[MAX];
    int n, time = 0, completed = 0;
    float avgWT = 0, avgTAT = 0;

    // Read the number of processes
    printf("Enter number of processes: ");
    scanf("%d", &n);

    if (n < 1 || n > MAX) {
        printf("Invalid number of processes.\n");
        return 1;
    }

    // Read process details and initialize remaining burst time
    for (int i = 0; i < n; i++) {
        p[i].pid = i + 1;
        printf("Enter AT and BT for P%d: ", i + 1);
        scanf("%d%d", &p[i].at, &p[i].bt);

        if (p[i].at < 0 || p[i].bt <= 0) {
            printf("Invalid arrival or burst time.\n");
            return 1;
        }

        p[i].remaining = p[i].bt;
    }

    // Continue scheduling until every process completes
    while (completed < n) {
        int idx = -1;

        // Select the arrived process with the shortest remaining time
        for (int i = 0; i < n; i++) {
            if (p[i].at <= time && p[i].remaining > 0) {
                if (idx == -1 ||
                    p[i].remaining < p[idx].remaining ||
                    (p[i].remaining == p[idx].remaining &&
                     p[i].at < p[idx].at)) {
                    idx = i;
                }
            }
        }

        // Advance time if no process has arrived
        if (idx == -1) {
            time++;
            continue;
        }

        // Execute the selected process for one time unit
        // A newly arrived process may preempt it at the next step
        p[idx].remaining--;
        time++;

        // Check whether the selected process has completed
        if (p[idx].remaining == 0) {
            p[idx].ct = time;

            // Calculate turnaround time and waiting time
            p[idx].tat = p[idx].ct - p[idx].at;
            p[idx].wt = p[idx].tat - p[idx].bt;

            // Update completed process count and total times
            avgWT += p[idx].wt;
            avgTAT += p[idx].tat;
            completed++;
        }
    }

    // Display scheduling results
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
