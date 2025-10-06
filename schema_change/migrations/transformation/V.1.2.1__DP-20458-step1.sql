-- changing materialization of this model to incremental, following these steps:
-- https://letsdeel.slack.com/archives/C0514AZSN9Z/p1755597807009119?thread_ts=1744306789.059239&cid=C0514AZSN9Z

-- to be able to merge this other PR
-- https://github.com/letsdeel/data/pull/19801

create or replace table transformation.fintech.int_contractor_balances_daily copy grants as
select *
from transformation.fintech.int_contractor_balances_daily;
