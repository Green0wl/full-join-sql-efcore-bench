This repository is a sandbox to benchmark EFCore-generated `FULL JOIN` emulation and PostgreSQL native `FULL JOIN`.

![benchmark output pic](./fnprofile/output.png)
![explain raw sql pic](./fnprofile/raw-sql-explain.png)
![explain efcore-generated sql pic](./fnprofile/efcore-sql-explain.png)
![meme about efcore linq queries](./fnprofile/meme.png)

If you want to try it on your own, then:
```bash
git clone https://github.com/Green0wl/full-join-sql-efcore-bench.git
cd full-join-sql-efcore-bench
docker-compose up -d
dotnet run -c Release # to get EFCore query in logs (optional)

# connect to the database in your preferred way
# and play with playground.sql to generate data in tables

# copy stats table from PostgreSQL into fnprofile/fnprofile.data
# so that gnuplot knows what benchmark results are.

cd fnprofile
gnuplot fnprofile.gpi # and open output.png then
```

There is no way to convert LINQ EFCore code to `FULL JOIN` on `e533e1fe1a (release/9.0)` since
any line of its source code knows about `FULL JOIN`:
```bash
efcore release/9.0 > grep -RPn -i -e "full[\n.\s]*join" --exclude-dir=obj --exclude-dir=bin
> # no lines found
```
