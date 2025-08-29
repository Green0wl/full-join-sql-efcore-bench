--create database sandbox;

--create table if not exists t0 (
--	n0 text
--);
--
--
--create table if not exists t1 (
--	n1 text
--);

--delete from t0;
--delete from t1;
--drop table t0;
--drop table t1;

--select count(n0) from t0
--select count(n1) from t1

--insert into t0
--select substr(md5(random()::text), 0, 4)
--from generate_series(0, 100 * 1000 - 1);
--
--insert into t1
--select substr(md5(random()::text), 0, 4)
--from generate_series(0, 100 * 1000 - 1);
















explain (analyze, verbose, costs, wal, timing, memory)

SELECT t.n0, t0.n1
FROM t0 AS t
LEFT JOIN t1 AS t0 ON t.n0 = t0.n1
UNION ALL
SELECT t2.n0, t1.n1
FROM t1 AS t1
LEFT JOIN t0 AS t2 ON t1.n1 = t2.n0
WHERE t2.n0 IS NULL






explain (analyze, verbose, costs, wal, timing, memory)

select * from t0
full join t1
on t0.n0 = t1.n1;











-- Gives zero rows if both queries are semantically equal.
(
	(
	select n0, n1 from (
		SELECT t.n0, t0.n1
		FROM t0 AS t
		LEFT JOIN t1 AS t0 ON t.n0 = t0.n1
		UNION ALL
		SELECT t2.n0, t1.n1
		FROM t1 AS t1
		LEFT JOIN t0 AS t2 ON t1.n1 = t2.n0
		WHERE t2.n0 IS NULL
	) as t
	order by t.n0
	)

	except
	
	(
	select n0, n1 from (
		select * from t0
		full join t1
		on t0.n0 = t1.n1
	) as t
	order by t.n0
	)
)
union all
(
	(
	select n0, n1 from (
		select * from t0
		full join t1
		on t0.n0 = t1.n1
	) as t
	order by t.n0
	)
	
	except
	
	(
	select n0, n1 from (
		SELECT t.n0, t0.n1
		FROM t0 AS t
		LEFT JOIN t1 AS t0 ON t.n0 = t0.n1
		UNION ALL
		SELECT t2.n0, t1.n1
		FROM t1 AS t1
		LEFT JOIN t0 AS t2 ON t1.n1 = t2.n0
		WHERE t2.n0 IS NULL
	) as t
	order by t.n0
	)
)






set session my.plain_sql = 
		'select * from t0
		full join t1
		on t0.n0 = t1.n1';
set session my.efcore_compiled_sql = 
		'SELECT t.n0, t0.n1
		FROM t0 AS t
		LEFT JOIN t1 AS t0 ON t.n0 = t0.n1
		UNION ALL
		SELECT t2.n0, t1.n1
		FROM t1 AS t1
		LEFT JOIN t0 AS t2 ON t1.n1 = t2.n0
		WHERE t2.n0 IS NULL';

drop function explain_query;
CREATE FUNCTION explain_query(sql TEXT) returns setof JSON AS $$
BEGIN
  RETURN QUERY EXECUTE 'EXPLAIN (analyze, verbose, costs, wal, timing, memory, format json) ' || sql;
END
$$
LANGUAGE plpgsql;

delete from temporary;
create table if not exists temporary(
	planning_time float,
	execution_time float
);

DO $$
DECLARE
    i int;
BEGIN
	FOR i IN SELECT 1 FROM generate_series(0, 1000) LOOP
		insert into temporary(planning_time, execution_time)
		select 
			to_number(json_array_elements(d)->>'Planning Time', '000000.0000'),
			to_number(json_array_elements(d)->>'Execution Time', '000000.0000')
		FROM 
			explain_query(current_setting('my.efcore_compiled_sql')::text) as d;
	END LOOP;
END $$;

select * from temporary;




select * from temp_efcore_compiled;
select * from temp_sql;
--create table temp_efcore_compiled as select * from temporary;



--alter table temp_efcore_compiled add column id BIGSERIAL primary key not null;

create table stats as
select 
	temp_sql.planning_time as raw_sql_planning_time,
	temp_sql.execution_time as raw_sql_execution_time,
	temp_efcore_compiled.planning_time as temp_efcore_compiled_planning_time,
	temp_efcore_compiled.execution_time as temp_efcore_compiled_execution_time
from 
temp_sql join temp_efcore_compiled
on temp_sql.id = temp_efcore_compiled.id
 


select * from stats







