-- int_eor_contract_requirements.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_eor_experience',
    tags = ['hourly', 'eor']
  )
}}

with final as (
    select

        -- Primary key
        ec.eor_contract_id,

        -- IDs
        ec.contract_id,
        ec.employee_profile_id,
        cr.contract_requirement_id as requirement_id,

        -- Strings
        c.country,
        c.state,
        coalesce(ctf.file_name, conf.file_name) as filename,

        -- Booleans
        cr.is_optional

    from
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__contract') }} as c
            on
                ec.contract_id = c.contract_id
                and c.contract_type = 'eor'
        inner join {{ ref('stg_deel_public__contract_requirements') }} as cr
            on
                c.country = cr.country
                and (c.state = cr.state or cr.state is null or c.state is null)
                and cr.type = 'employee'
        left join {{ ref('stg_deel_public__contract_files') }} as ctf
            on
                c.contract_id = ctf.contract_id
                and cr.contract_requirement_id = ctf.contract_requirement_id
        left join {{ ref('stg_deel_public__contractor_files') }} as conf
            on ec.employee_profile_id = conf.profile_id
)

select *
from final
