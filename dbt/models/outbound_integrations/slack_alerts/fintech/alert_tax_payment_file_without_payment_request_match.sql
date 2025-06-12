-- alert_tax_payment_file_without_payment_request_match

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with final as (
    select t.tax_payment_file_id
    from {{ ref('stg_deel_tax_filing__tax_payment_files') }} as t
        left join {{ ref('stg_deel_payments__payment_requests') }} as pr
            on t.tax_payment_file_id = pr.client_ref
    where pr.client_ref is null
)

select final.*
from final
