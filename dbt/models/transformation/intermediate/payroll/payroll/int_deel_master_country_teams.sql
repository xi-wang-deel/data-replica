-- int_deel_master_country_teams.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with prm_cfm_countries as (
    select
        country_code,
        country_name,
        region,
        sub_region,
        trim(p.value::string) as prm,
        trim(pb.value::string) as prm_backup,
        trim(c.value::string) as cfm
    from
        {{ ref('stg_google_sheets_deel__master_country_teams') }} as mct,
    lateral split_to_table(mct.prm, ',') as p,
    lateral split_to_table(mct.prm_back_up, ',') as pb,
    lateral split_to_table(mct.cfm, ',') as c
),

deel_employee as (
    select
        deel_profile_id,
        deel_work_email
    from
        {{ ref('int_deel_employees') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['pcc.country_code', 'pcc.prm', 'pcc.prm_backup', 'pcc.cfm']) }} as unique_key,
        prm.deel_profile_id as prm_deel_profile_id,
        prm_b.deel_profile_id as prm_backup_deel_profile_id,
        cfm.deel_profile_id as cfm_deel_profile_id,

        -- Strings
        pcc.country_code,
        pcc.country_name,
        pcc.region,
        pcc.sub_region,
        pcc.prm,
        pcc.prm_backup,
        pcc.cfm

    from prm_cfm_countries pcc
        left join deel_employee prm
            on pcc.prm = prm.deel_work_email
        left join deel_employee prm_b
            on pcc.prm_backup = prm_b.deel_work_email
        left join deel_employee cfm
            on pcc.cfm = cfm.deel_work_email
)

select *
from final
qualify row_number() over (partition by unique_key order by 1) = 1 -- sheets source has duplication
