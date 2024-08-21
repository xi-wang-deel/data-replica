use schema raw.api;
use role unloader;
use warehouse integrations;      
COPY INTO @s3_stage_looker_exports/ARR_customer.csv from 
(select
    row_number,
    organization_id as "Organization ID",
    arr_in_usd as "ARR in USD"
from outbound_integrations.dbt_s3_unload.arr_customer_s3_export) 
SINGLE=true overwrite=true HEADER=TRUE;
