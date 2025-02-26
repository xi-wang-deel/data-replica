-- em_fivetran_tables_to_stop_syncing.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

with fivetran_active_rows_last_6_months as (
    select
        mar.connector_name,
        'raw.' || mar.schema_name || '.' || mar.table_name as full_table_name,
        round(avg(mar.active_rows_paid_monthly)) as avg_monthly_paid_active_rows
    from {{ ref('stg_fivetran_deel__mar_table_history') }} as mar
        inner join {{ ref('fivetran_saas_connectors') }} as conn on lower(mar.connector_name) = conn.connector_name
    where
        mar.date_month > current_date - interval '6 month'
        -- postgres tables are excluded at this stage as they are not coming from saas connectors
        and mar.connector_type not in ('aurora_postgres', 'postgres_rds')
        -- this raw table is temporarily used by Antonin Janmot, a stg model will soon be created
        and full_table_name != 'raw.netsuite2.transactionaccountingline'
    group by 1, 2
),

raw_tables_in_use as (
    select 'raw.' || connector_name || '.' || table_name as full_table_name
    from {{ ref('em_fivetran_raw_tables_in_use') }}
    group by 1
),

final as (
    select far.*
    from fivetran_active_rows_last_6_months as far
        left join raw_tables_in_use as rtu on far.full_table_name = rtu.full_table_name
    where rtu.full_table_name is null
)

select *
from final
