-- int_eor_contract_templates.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with profiles as (

    select *
    from {{ ref('stg_deel_public__profile') }}

),

last_updates as (

    select
        template_id,
        max(created_at) as last_updated_at,
        max_by(profile_id, created_at) as profile_id,
        max_by(type, created_at) as last_update_type
    from {{ ref('stg_deel_eor_experience__template_events') }}
    group by 1

),


final as (

    select

        -- IDs
        t.template_id,
        t.organization_id,
        t.origin_template_id,
        eatd.deel_entity_id,

        -- Strings
        t.prefix || ' ' || t.name || ' ' || t.suffix as template_name,
        tt.name as template_type,
        t.status,
        t.country_code,
        r.region_name,
        p.name as legal_owner_name,
        ll.language,
        o.name as organization_name,
        lu.last_update_type,
        lup.name as last_update_actioner_name,
        lup.email as last_update_actioner_email,

        -- Booleans
        eatd.is_auto_send_out_enabled,
        t.secondary_language_locale_id is not null as is_bilingual,

        -- Timestamps
        lu.last_updated_at

    from {{ ref('stg_deel_eor_experience__templates') }} as t
        inner join
            {{ ref('stg_deel_eor_experience__template_types') }} as tt
            on t.type_id = tt.template_type_id
        left join
            {{ ref('stg_deel_eor_experience__eor_employee_agreement_template_details') }} as eatd
            on t.template_id = eatd.template_id
        left join
            {{ ref('stg_deel_common__regions') }} as r
            on
                t.region_code = r.region_code
                and t.country_code = r.country_code
        left join
            profiles as p
            on t.legal_owner_profile_id = p.profile_id
        left join
            {{ ref('stg_deel_common__language_locales') }} as ll
            on t.secondary_language_locale_id = ll.language_locale_id
        left join
            {{ ref('stg_deel_public__organizations') }} as o
            on t.organization_id = o.organization_id
        left join last_updates as lu
            on t.template_id = lu.template_id
        left join profiles as lup
            on lu.profile_id = lup.profile_id

)

select *
from final
