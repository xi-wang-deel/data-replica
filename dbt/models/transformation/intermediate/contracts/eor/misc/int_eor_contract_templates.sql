-- int_eor_contract_templates.sql

{{ config(
    materialized = "view",
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- IDs
        t.template_id,
        t.organization_id,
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

        -- Booleans
        eatd.is_auto_send_out_enabled,
        t.secondary_language_locale_id is not null as is_bilingual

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
            {{ ref('stg_deel_public__profile') }} as p
            on t.legal_owner_profile_id = p.profile_id
        left join
            {{ ref('stg_deel_common__language_locales') }} as ll
            on t.secondary_language_locale_id = ll.language_locale_id
        left join
            {{ ref('stg_deel_public__organizations') }} as o
            on t.organization_id = o.organization_id

)

select *
from final
