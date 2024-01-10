-- int_contractor_document_requirement_spine.sql

{{
    config(
        materialized = 'table',
        unique_key = 'unique_key',
        schema = 'product',
        tags = ['hourly']
    )
}}

with requirement_spine as (
    select
        contract_requirements.contract_requirement_id,
        contract_requirements.country,
        contract_requirements.description,
        contract_requirements.title,
        requirement_product_types.product_type as type,
        requirement_product_types.required_type
    from {{ ref('stg_deel_public__contract_requirements') }} as contract_requirements
        inner join {{ ref('stg_deel_public__contract_requirement_product_types') }} as requirement_product_types
            on contract_requirements.contract_requirement_id = requirement_product_types.contract_requirement_id
    where
        requirement_product_types.product_type in ('individual', 'company')
        and contract_requirements.is_obsolete = false
),

passport_requirement_country_cross_join as (
    select
        rs.contract_requirement_id,
        c.alpha_2 as country,
        rs.type,
        rs.title,
        rs.description,
        rs.required_type
    from requirement_spine as rs
        cross join {{ ref('dim_country') }} as c
    where rs.contract_requirement_id = '1'
),

requirement_spine_for_cross_join as (
    select
        contract_requirement_id,
        country,
        type,
        title,
        description,
        required_type
    from requirement_spine

    union

    select *
    from passport_requirement_country_cross_join
    where country is not null

),

profiles as (
    select distinct
        profile_id,
        case
            when company_type = 'individual' then tax_residence_country
            else country
        end as country,
        company_type,
        created_at as profile_created_at
    from {{ ref('stg_deel_public__profile') }}
    where profile_type in ('contractor')
),

profiles_with_contracts as (
    select
        p.profile_id,
        p.profile_created_at,
        c.contract_id,
        c.has_required_docs,
        c.is_active_now,
        p.company_type,
        p.country,
        c.created_at
    from
        profiles as p
        left join {{ ref('int_contracts') }} as c
            on p.profile_id = c.contractor_profile_id
    where
        c.contract_type_group != 'eor'
),

profile_file_join as (
    select
        coalesce(p.profile_id, cf.profile_id) as profile_id,
        p.country as profile_country,
        p.company_type,
        cf.requirement_id,
        cf.file_id,
        cf.file_name,
        cf.status,
        cf.created_at,
        cf.approved_at
    from
        profiles as p
        left join {{ ref('stg_deel_public__contractor_files') }} as cf
            on p.profile_id = cf.profile_id
),

profile_requirement_cross_join as (
    select
        rs.contract_requirement_id,
        p.profile_id,
        p.contract_id,
        p.profile_created_at,
        p.company_type,
        p.country,
        p.has_required_docs,
        p.is_active_now,
        p.created_at
    from
        profiles_with_contracts as p
        cross join requirement_spine_for_cross_join as rs
    where
        p.country = rs.country
        and p.company_type = rs.type
),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['prc.contract_requirement_id', 'prc.profile_id', 'prc.contract_id', 'rs.type']) }} as unique_key,
        prc.contract_requirement_id,
        prc.profile_id,
        prc.contract_id,
        prc.profile_created_at,
        prc.company_type,
        prc.country,
        prc.has_required_docs,
        prc.is_active_now,
        prc.created_at as contract_created_at,
        rs.type,
        rs.title,
        rs.description,
        rs.required_type,
        coalesce(pf.file_id is not null, false) as has_file_upload,
        pf.file_id,
        pf.file_name,
        pf.status,
        pf.created_at,
        pf.approved_at
    from
        profile_requirement_cross_join as prc
        left join requirement_spine as rs
            on prc.contract_requirement_id = rs.contract_requirement_id
        left join profile_file_join as pf
            on
                prc.contract_requirement_id = pf.requirement_id
                and prc.profile_id = pf.profile_id
)

select *
from final
