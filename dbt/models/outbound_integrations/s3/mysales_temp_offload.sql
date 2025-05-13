-- mysales_temp_offload.sql
{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['mysales_temp_offload']
) }}

select *
from raw.deel_public.my_sales_arrs
where
    _fivetran_deleted
    and crediting_month = '2025-04-01'
    and date_trunc('hour', _fivetran_synced) = '2025-05-09T23:00:00'::timestamp
