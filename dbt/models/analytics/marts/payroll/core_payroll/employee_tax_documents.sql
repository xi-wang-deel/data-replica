-- employee_tax_documents.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employee_tax_document_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with prepare_tax_approval as (
    select
        *,
        row_number() over (partition by employee_tax_document_id order by approved_at asc) as rn
    from {{ ref('stg_deel_public__employee_tax_document_approvals') }}
),

count_tax_approval as (
    select
        employee_tax_document_id,
        count(*) as total_row
    from prepare_tax_approval
    group by employee_tax_document_id
),

document_approval_date_and_user as (
    select
        p.employee_tax_document_id,
        max(case when p.rn = 1 then p.user_id end) as first_approval_user_id,
        max(case when p.rn = c.total_row then p.user_id end) as last_approval_user_id,
        max(case when p.rn = 1 then p.approved_at end) as first_approval_at,
        max(case when p.rn = c.total_row then p.approved_at end) as last_approval_at
    from prepare_tax_approval as p
        left join count_tax_approval as c
            on p.employee_tax_document_id = c.employee_tax_document_id
    group by p.employee_tax_document_id
),

int_contracts as (
    select *
    from {{ ref('int_contracts') }}
),

active_contracts as (
    select
        contract_country as country,
        count(distinct case when is_active_now and contract_type_main = 'peo' then contract_oid end) as count_total_active_peo_contracts,
        count(distinct case when is_active_now and contract_type_main = 'eor' then contract_oid end) as count_total_active_eor_contracts,
        count(distinct case when is_active_now and contract_type_main = 'gp' then contract_oid end) as count_total_active_gp_contracts,
        count(distinct case when is_active_now and contract_type_main = 'hris' then contract_oid end) as count_total_active_hris_contracts
    from int_contracts
    where contract_type_main in ('peo', 'eor', 'gp', 'hris')
    group by contract_country
),

final as (
    select
        -- IDs
        d.employee_tax_document_id,
        coalesce(d.contract_oid, c.contract_oid) as contract_oid,
        d.eor_contract_id,
        d.gp_contract_id,
        d.hris_contract_id,
        d.peo_contract_id,
        c.worker_profile_id as contractor_profile_id,
        c.worker_profile_id as employee_profile_id,
        d.tax_document_package_id,
        dp.client_legal_entity_id,
        d.rejected_by_id,
        d.uploader_id,
        da.first_approval_user_id,
        da.last_approval_user_id,
        d.published_by,

        -- Strings
        d.status,
        d.file,
        dp.document_type,
        dp.country,
        dp.experience_type,
        dp.year,

        -- Numbers
        ac.count_total_active_peo_contracts,
        ac.count_total_active_eor_contracts,
        ac.count_total_active_gp_contracts,
        ac.count_total_active_hris_contracts,

        -- Booleans
        coalesce(c.is_active_now, false) as is_active_now, -- the null are cases with contract deleted or tax document REJECTED without contract ID

        -- Dates

        -- Timestamps
        da.first_approval_at,
        da.last_approval_at,
        d.published_at,
        d.rejected_at,
        d.created_at,
        d.updated_at

    from
        {{ ref('stg_deel_public__employee_tax_documents') }} as d
        left join document_approval_date_and_user as da
            on d.employee_tax_document_id = da.employee_tax_document_id
        left join {{ ref('stg_deel_public__employee_tax_document_packages') }} as dp
            on d.tax_document_package_id = dp.employee_tax_document_package_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on d.eor_contract_id = ec.eor_contract_id
        left join int_contracts as c
            on coalesce(ec.contract_id, d.gp_contract_id, d.hris_contract_id, d.peo_contract_id) = c.contract_id
        left join active_contracts as ac
            on dp.country = ac.country
)

select *
from final
