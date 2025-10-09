use context dcic2024

include csv

# Load flights table (columns will be strings initially)
flights-raw = load-table: rownames, 
  dep_time, 
  sched_dep_time, 
  dep_delay, arr_time, 
  sched_arr_time, 
  arr_delay, 
  carrier, 
  flight, 
  tailnum, 
  origin, 
  dest, 
  air_time, 
  distance, 
  hour, 
  minute, 
  time_hour
  source: csv-table-file("flights.csv", default-options)
end

# Convert string columns to numbers
flights = flights-raw
  .transform-column("rownames", lam(v): string-to-number(v).value end)
  .transform-column("dep_time", lam(v): string-to-number(v).value end)
  .transform-column("sched_dep_time", lam(v): string-to-number(v).value end)
  .transform-column("dep_delay", lam(v): string-to-number(v).value end)
  .transform-column("arr_time", lam(v): string-to-number(v).value end)
  .transform-column("sched_arr_time", lam(v): string-to-number(v).value end)
  .transform-column("arr_delay", lam(v): string-to-number(v).value end)
  .transform-column("flight", lam(v): string-to-number(v).value end)
  .transform-column("air_time", lam(v): string-to-number(v).value end)
  .transform-column("distance", lam(v): string-to-number(v).value end)
  .transform-column("hour", lam(v): string-to-number(v).value end)
  .transform-column("minute", lam(v): string-to-number(v).value end)


# Exercise 1: Long Flights

fun is-long-flight(r :: Row) -> Boolean:
  doc: "Returns true if the flight distance is >= 1500 miles"
  r["distance"] >= 1500
where:
  is-long-flight(flights.row-n(0)) is false  # distance 1400
  is-long-flight(flights.row-n(1)) is false  # distance 1416
  is-long-flight(flights.row-n(14)) is true  # distance 2565
end

# Filter for long flights
long-flights = filter-with(flights, is-long-flight)

# Order by air_time descending (largest first)
long-flights-ordered = order-by(long-flights, "air_time", false)

# Extract the carrier, origin, and dest of the flight with longest air_time
longest-flight = long-flights-ordered.row-n(0)
"Exercise 1 - Longest flight:"
"Carrier: " + longest-flight["carrier"]
"Origin: " + longest-flight["origin"]
"Destination: " + longest-flight["dest"]
"Air time: " + num-to-string(longest-flight["air_time"])


# Exercise 2: Delayed Morning Flights

fun is-delayed-departure(r :: Row) -> Boolean:
  doc: "Returns true if departure delay is >= 30 minutes"
  r["dep_delay"] >= 30
where:
  is-delayed-departure(flights.row-n(0)) is false  # dep_delay 2
  is-delayed-departure(flights.row-n(2)) is false  # dep_delay 2 (not 33)
end

fun is-morning-sched-dep(r :: Row) -> Boolean:
  doc: "Returns true if scheduled departure time is before noon (< 1200)"
  r["sched_dep_time"] < 1200
where:
  is-morning-sched-dep(flights.row-n(0)) is true   # sched_dep_time 515
  is-morning-sched-dep(flights.row-n(5)) is true   # sched_dep_time 559
end

# Filter for delayed departures (>= 30 minutes)
delayed-flights = filter-with(flights, lam(r): r["dep_delay"] >= 30 end)

# Filter for morning departures (before noon)
delayed-morning = filter-with(delayed-flights, lam(r): r["sched_dep_time"] < 1200 end)

# Filter for distance > 500
delayed-morning-long = filter-with(delayed-morning, lam(r): r["distance"] > 500 end)

# Order by dep_delay descending (worst delays first)
worst-delayed = order-by(delayed-morning-long, "dep_delay", false)

# Extract flight number, origin, and dep_delay of worst flight
worst-flight = worst-delayed.row-n(0)
"Exercise 2 - Worst delayed morning flight:"
"Flight number: " + num-to-string(worst-flight["flight"])
"Origin: " + worst-flight["origin"]
"Departure delay: " + num-to-string(worst-flight["dep_delay"]) + " minutes"


# Exercise 3: Clean Delays + Compute Effective Speed

# Replace negative dep_delay with 0
flights-clean-dep = transform-column(flights, "dep_delay", 
  lam(delay): 
    if delay < 0:
      0
    else:
      delay
    end
  end)

# Replace negative arr_delay with 0
flights-clean = transform-column(flights-clean-dep, "arr_delay",
  lam(delay):
    if delay < 0:
      0
    else:
      delay
    end
  end)

# Add effective_speed column (distance / (air_time / 60))
flights-with-speed = build-column(flights-clean, "effective_speed",
  lam(r):
    if r["air_time"] > 0:
      r["distance"] / (r["air_time"] / 60)
    else:
      0
    end
  end)

# Order by effective_speed descending
fastest-flights = order-by(flights-with-speed, "effective_speed", false)

# Extract carrier, origin, and dest of fastest flight
fastest = fastest-flights.row-n(0)
"Exercise 3 - Fastest flight:"
"Carrier: " + fastest["carrier"]
"Origin: " + fastest["origin"]
"Destination: " + fastest["dest"]
"Effective speed: " + num-to-string(fastest["effective_speed"]) + " mph"


# Exercise 4: Discount Late Arrivals + On-Time Score

fun apply-arrival-discount(t :: Table) -> Table:
  doc: "Reduces arr_delay by 20% when 0 <= arr_delay <= 45"
  transform-column(t, "arr_delay",
    lam(delay):
      if (delay >= 0) and (delay <= 45):
        delay * 0.8
      else:
        delay
      end
    end)
where:
  test-table = table: arr_delay
    row: -10
    row: 0
    row: 30
    row: 60
  end
  
  result = apply-arrival-discount(test-table)
  
  result.row-n(0)["arr_delay"] is -10  # unchanged (negative)
  result.row-n(1)["arr_delay"] is 0    # 0 * 0.8 = 0
  result.row-n(2)["arr_delay"] is 24   # 30 * 0.8 = 24
  result.row-n(3)["arr_delay"] is 60   # unchanged (> 45)
end

# Apply discount to flights
flights-discounted = apply-arrival-discount(flights-with-speed)

# Add on_time_score column
# score = 100 - (dep_delay - arr_delay) - (air_time / 30)
flights-scored = build-column(flights-discounted, "on_time_score",
  lam(r):
    # Set negative delays to 0
    dep = if r["dep_delay"] < 0: 0 else: r["dep_delay"] end
    arr = if r["arr_delay"] < 0: 0 else: r["arr_delay"] end
    
    # Calculate score
    score = 100 - (dep - arr) - (r["air_time"] / 30)
    
    # Set negative scores to 0
    if score < 0:
      0
    else:
      score
    end
  end)

# Order by on_time_score descending, then by distance ascending
flights-ordered-score = order-by(flights-scored, "on_time_score", false)
flights-final = order-by(flights-ordered-score, "distance", true)

# Extract top two flights
top-flight-1 = flights-final.row-n(0)
top-flight-2 = flights-final.row-n(1)

#| "Exercise 4 - Top two flights by on-time score:"
"Flight 1:"
"Carrier:" + top-flight-1["carrier"]
"Flight:" + num-to-string(top-flight-1["flight"])
"Origin:" + top-flight-1["origin"]
"Destination:" + top-flight-1["dest"]
"On-time score:" + num-to-string(top-flight-1["on_time_score"])

"Flight 2:"
"Carrier:" + top-flight-2["carrier"]
"Flight:" + num-to-string(top-flight-2["flight"])
"Origin:" + top-flight-2["origin"]
"Destination:" + top-flight-2["dest"]
   "On-time score:" + num-to-string(top-flight-2["on_time_score"]) |#