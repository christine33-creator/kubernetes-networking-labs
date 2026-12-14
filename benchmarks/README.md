# Benchmark notebook

Start with one question. How does the cost of updating a single Service change as total Service count grows?

Keep endpoint count per Service, hardware and proxy mode fixed. Compare the same workload across two commits. Record the kernel, Go version, command, warmup, repetition count and raw output.

| Commit | Services | Changed | Runs | Median sync time | Bytes allocated per sync |
|---|---:|---:|---:|---:|---:|

Report variability and distinguish proxy processing time from end-to-end traffic recovery.
