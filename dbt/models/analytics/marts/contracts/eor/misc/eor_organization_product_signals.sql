-- eor_organization_product_signals.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    tags = ['daily']
) }}

with signals as ( -- pull in all signals
    select *
    from {{ ref('eor_product_signals') }}

    {% if is_incremental() %}  --noqa

        where created_at > (select max(created_at) from {{ this }})

    {% endif %}
),

aggregation as (
    select
        {{ dbt_utils.generate_surrogate_key(['created_at', 'organization_id']) }} as unique_key,
        sf_account_id,
        sf_owner_user_id,
        sf_main_poc_id,
        organization_id,
        organization_name,
        left(coalesce(organization_name, ''), 70) || ' ' || created_quarter as referral_name,
        recommended_product,
        created_quarter,
        created_at,
        updated_at,
        listagg(signal_name, '; ') as signal_names,
        listagg(unit_details, '; ') as unit_details,
        sum(unit_ct) as unit_ct,
        count(distinct signal_id) as count_signals
    from signals
    group by all
),

final as (
    select
        unique_key,
        sf_account_id,
        sf_owner_user_id,
        sf_main_poc_id,
        organization_id,
        organization_name,
        referral_name,
        signal_names,
        count_signals,
        case -- there is a limit on this field of 10K, so we have a case statement to treat cases over 10K
            when length(unit_details) > 10000 then unit_ct || ' Units Impacted'
            else unit_details
        end as unit_details,
        recommended_product,
        created_quarter,
        created_at,
        updated_at
    from aggregation
)

select *
from final
