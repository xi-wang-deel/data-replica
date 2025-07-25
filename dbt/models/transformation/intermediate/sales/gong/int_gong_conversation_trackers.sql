-- int_gong_conversation_trackers.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

with

conversation_trackers as (
    select
        conversation_key,
        tracker_id,
        tracker_count
    from {{ ref('stg_gong_data_cloud__conversation_trackers') }}
),

trackers as (
    select
        tracker_id,
        tracker_type,
        tracker_name
    from {{ ref('stg_gong_data_cloud__trackers') }}
    where tracker_name is not null
),

tracker_details as (
    select
        ct.conversation_key,
        ct.tracker_id,
        tr.tracker_type,
        tr.tracker_name,
        ct.tracker_count
    from conversation_trackers as ct
        left join trackers as tr
            on ct.tracker_id = tr.tracker_id
),

tracker_mapping as (
    select
        *,
        case
            when tracker_name ilike any ('%%gp%%', '%%global payroll%%') then 'gp'
            when tracker_name ilike any ('%%contractor%%') then 'ic'
            when tracker_name like any ('%EOR%') then 'eor'
            when tracker_name = 'Deel Shield' then 'shd'
            when tracker_name = 'PEO' then 'peo'
            when tracker_name like ('%HRIS%') then 'hris'
            when tracker_name = 'Deel Engage' then 'eng'
            when tracker_name in ('US Payroll', 'Embedded Payroll') then 'usp'
            when tracker_name = 'Immigration and Mobility' then 'mob'
            when
                tracker_name in (
                    'Hofy + Deel IT', 'Deel IT', 'Deel Equipment', 'Device Lifecycle Management', 'Mobile Device Management', 'End Point Protection'
                )
                then 'it'
            else 'no_primary_product'
        end as conversation_primary_product_code

    from tracker_details
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['conversation_key', 'tracker_type', 'tracker_name']) }} as unique_key,
        conversation_key,
        listagg(tracker_id, ' | ') within group (order by tracker_id) as tracker_id_list,
        tracker_type,
        tracker_name,
        sum(tracker_count) as tracker_count,
        conversation_primary_product_code
    from tracker_mapping
    group by all
)

select * from final
