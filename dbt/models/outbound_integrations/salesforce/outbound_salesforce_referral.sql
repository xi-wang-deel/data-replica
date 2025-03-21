-- outbound_salesforce_referral.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce'],
    unique_key = 'unique_key'
) }}

with amplitude_events as (
    select
        *,
        event_at::date as event_date
    from {{ ref('int_amplitude_events') }}
    where
        event_at::date <= current_date
        {% if is_incremental() %} --noqa
            and event_at::date > (select max(updated_at::date) from {{ this }}) --noqa
        {% endif %} --noqa
),

organizations as (
    select * from {{ ref('base_organization') }}
),

profiles as (
    select * from {{ ref('stg_deel_public__profile') }}
),

eor_signals as (
    select *
    from {{ ref('eor_organization_product_signals') }}
    where
        (
            contains(signal_names, 'Temporary EOR quote requested while client opens entity') -- signal 1, we want to keep all of these
            or sf_owner_user_id in (
                '005Vw000003JsvpIAC', -- orla.white@deel.com
                '0056Q000008S9FYQA0', -- adam.shi@deel.com
                '0056Q000008SChaQAG', -- manuela.riquelme@deel.com
                '005Vw000001PioTIAS' -- anthony.vogel@deel.com
            ) -- volunteer reps for the new signals
        )
    {% if is_incremental() %} --noqa
            and created_at::date >= (select max(updated_at::date) from {{ this }})
    {% endif %}
),

peo_signals as (
    select *
    from {{ ref('peo_organization_product_signals') }}
    {% if is_incremental() %} --noqa
        where created_at::date >= (select max(updated_at::date) from {{ this }})
    {% endif %}
),

upsell_signals as (
    select
        {{ dbt_utils.generate_surrogate_key(['org.account_id', 'a.event_date']) }} as unique_key,
        org.account_id,
        min(a.campaign_name) as referral_name,
        'Upsell' as signal_names,
        1 as count_signals,
        listagg(distinct pr.profile_id, ', ') as unit_details,
        listagg(distinct pr.email, ', ') as profile_email_list,
        null as additional_details,
        min(a.upsell_product) as recommended_product,
        to_varchar(min(a.event_at), 'yyyy-MM-ddTHH:mi:ss.000000Z') as created_at,
        current_timestamp as updated_at
    from amplitude_events as a
        left join organizations as org
            on a.organization_uuid = org.organization_uuid
        left join profiles as pr
            on a.profile_uuid = pr.profile_uuid
    where
        a.event_action = 'Referral'
        and a.event_product = 'Upsell'
    group by all
),

eor_organization_signals as ( -- pull in all signals
    select
        unique_key,
        sf_account_id as account_id,
        referral_name,
        signal_names,
        count_signals,
        unit_details,
        null as profile_email_list,
        null as additional_details,
        recommended_product,
        created_at,
        updated_at
    from eor_signals
),

peo_organization_signals as (
    select
        unique_key,
        sf_account_id as account_id,
        referral_name,
        signal_names,
        count_signals,
        unit_details,
        null as profile_email_list,
        null as additional_details,
        recommended_product,
        created_at,
        updated_at
    from peo_signals
),

unioned as (
    select *
    from eor_organization_signals

    union all

    select *
    from peo_organization_signals

    union all

    select *
    from upsell_signals
),

final as (
    select
        *,
        'Upsell' as referral_type,
        'Submitted' as stage,
        '0126Q000000QB9tQAG' as record_type_id
    from unioned
    where account_id is not null
)

select * from final
