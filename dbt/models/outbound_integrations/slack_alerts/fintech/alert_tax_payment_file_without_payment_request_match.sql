-- alert_tax_payment_file_without_payment_request_match

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with sent_results as (
    select
        r.*,
        f.value['TAX_PAYMENT_FILE_ID'] as sent_tax_payment_file_id
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
    where
        r.dag_name ilike '%alert_tax_payment_file_without_payment_request_match%'
        and sent_tax_payment_file_id is not null
),

final as (
    select t.tax_payment_file_id
    from {{ ref('stg_deel_tax_filing__tax_payment_files') }} as t
        left join {{ ref('stg_deel_payments__payment_requests') }} as pr
            on t.tax_payment_file_id = pr.client_ref
    where pr.client_ref is null
)

select final.*
from final
    left join sent_results as sr
        on final.tax_payment_file_id = sr.sent_tax_payment_file_id
where sr.sent_tax_payment_file_id is null
