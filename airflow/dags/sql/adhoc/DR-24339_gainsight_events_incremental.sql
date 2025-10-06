create or replace table outbound_integrations.dbt_gainsight.gainsight_events copy grants as
select *
from outbound_integrations.dbt_gainsight.gainsight_events;