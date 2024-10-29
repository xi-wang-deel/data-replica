-- i9_sections_1.sql

{{ config(
    materialized = 'table',
    unique_key = 'id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with i9_sections_1 as (
    select *
    from {{ ref('stg_deel_public__i9_sections_1') }}
),

profiles as (
    select
        user_id,
        name,
        username,
        row_number() over (partition by user_id order by created_at desc) as user_id_rank

    from
        {{ ref('int_profile') }}

    qualify user_id_rank = 1
),

final as (
    select

        -- IDs
        i.id,
        i.contract_id,
        i.reviewer_id,

        -- Strings
        i.arn_uscis_number,
        i.preparer_or_translator_zip,
        i.city,
        i.us_ssn,
        i.signature,
        i.i94_number,
        i.additional_document_type,
        i.preparer_or_translator_address,
        i.preparer_or_translator_city,
        i.street,
        i.rejection_reason,
        split_part(i.rejection_reason, ':', 1) as rejection_reason_type,
        i.state,
        i.legal_status,
        i.first_name,
        i.email,
        i.zip,
        i.last_name,
        i.middle_name,
        i.other_last_name,
        i.preparer_or_translator_first_name,
        i.preparer_or_translator_state,
        i.phone,
        i.preparer_or_translator_last_name,
        i.passport_number,
        i.passport_issuing_country,
        i.apartment,
        i.status,
        p.name as reviewer_name,
        p.username as reviewer_username,


        -- Numerics

        -- Booleans
        i.preparer_or_translator,

        -- Dates
        i.dob,

        -- Timestamps
        cont.created_at as contract_created_at,
        cont.activated_at as contract_activated_at,
        cont.start_date as contract_start_date,
        i.created_at,
        i.updated_at,
        i.approved_at,
        i.rejected_at,
        i.authorized_to_work_until

    from
        i9_sections_1 as i
        left join profiles as p
            on i.reviewer_id = p.user_id
        left join {{ ref('int_contracts') }} as cont
            on i.contract_id = cont.contract_id
)

select *
from final
