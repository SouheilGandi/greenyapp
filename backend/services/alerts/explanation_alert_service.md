| **debounceCache** | Stores the*first*time a sensor breached. If the breach ends before `debounceMs`, nothing is written to Mongo. |
| ----------------- | ------------------------------------------------------------------------------------------------------------- |

| **bulkOps** | All DB writes happen in**one** `bulkWrite`, vastly faster than per-sensor calls. |
| ----------- | -------------------------------------------------------------------------------- |

| **hysteresis** | Requires the reading to fall at least 5 % inside the safe range before resolving; avoids flapping. |
| -------------- | -------------------------------------------------------------------------------------------------- |

| **cache delete** | When reading returns to normal, cache entry is cleared. |
| ---------------- | ------------------------------------------------------- |

Goals:

Ignore any spike that lasts less than the debounce window (default 5 s) and

add a small **hysteresis band** so an alert only resolves when the reading

is a little _inside_ the safe zone.
