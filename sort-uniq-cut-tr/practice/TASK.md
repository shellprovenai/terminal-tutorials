PRACTICE — lesson 27: sort, uniq -c, cut and tr
-----------------------------------------------
/work/ps.txt is a process list with aligned columns (PID, USER,
%MEM, COMMAND) and /work/sales.csv is a list of orders
(id,product,amount). Don't change either file.

1. Write how many processes each user runs to /work/users.txt,
   in the "count user" format of uniq -c, busiest user first.
   No header line. Careful: the columns are aligned with
   several spaces, and the same user is not on neighbouring
   lines.
2. Write the 3 orders with the biggest amount to
   /work/top3.txt, biggest first, as full CSV lines
   (like 6,laptop,1000). No header line.

Check: sh /practice/check.sh     Answer: /practice/solution.md
