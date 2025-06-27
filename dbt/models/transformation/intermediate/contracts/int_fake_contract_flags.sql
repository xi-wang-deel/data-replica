-- int_fake_contract_flags.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with unique_employment_terms as (

    select
        contract_oid,
        name,
        job_title,
        scope
    from {{ ref('int_employment_terms') }}
    qualify row_number() over (partition by contract_oid order by is_active_employment_term desc, employment_term_effective_date desc) = 1

),

contracts as (

    select
        c.contract_id,
        c.created_at,
        c.contractor_signature,
        c.client_signature,
        c.contractor_signature is not null and c.client_signature is not null as is_fully_countersigned,
        c.status,
        coalesce(es.employee_legal_name, worker_profiles.name, terms.name) as worker_name,
        coalesce(es.employee_email, worker_profiles.email) as worker_email,
        worker_profiles.email as worker_personal_email,
        coalesce(es.job_title, c.job_title_name, worker_profiles.job_title, terms.job_title) as job_title,
        coalesce(es.scope, terms.scope) as scope,
        eor.quote,
        eor.quote_rejection_reason,
        es.employee_address,
        org.name as company_name
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('int_worker_profile_to_contract_mapping') }} as worker_profiles
            on c.contract_id = worker_profiles.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor
            on c.contract_id = eor.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                eor.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join unique_employment_terms as terms
            on c.contract_oid = terms.contract_oid
        left join {{ ref('base_team') }} as base_team
            on c.team_id = base_team.team_id
        left join {{ ref('int_eor_contract_org_referential') }} as employee_org
            on c.contract_id = employee_org.employee_contract_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on coalesce(base_team.organization_id, employee_org.organization_id) = org.organization_id

),

individual_rules as (

    select

        *,

        -- Use specific values for job_title and scope, as these often contain "test" (e.g. Test Specialist)
        lower(worker_name) like '%test%'
        or lower(worker_email) like '%test%'
        or lower(job_title) in ('test', 'teste', 'test title', 'test job', 'ic test', 'this is a test', 'test test', 'testing')
        or lower(scope) in ('test', 'test test', 'testing')
        or lower(quote_rejection_reason) like '%test%'
        or regexp_instr(employee_address, '\\btest\\b', 1, 1, 0, 'i') > 0 as contains_test,

        -- Exclude email, as these may often legitimately contain "tbd"
        lower(worker_name) like '%tbd%'
        or lower(employee_address) like '%tbd%'
        or lower(job_title) like '%tbd%'
        -- Restrict length to avoid inclusions of TBD in legitimate job scopes
        or (lower(scope) like '%tbd%' and length(scope) < 150) as contains_tbd,

        -- Exclude email, as these may often legitimately contain "tbc"
        lower(worker_name) like '%tbc%'
        or lower(employee_address) like '%tbc%'
        or lower(job_title) like '%tbc%'
        -- Restrict length to avoid inclusions of TBC in legitimate job scopes
        or (lower(scope) like '%tbc%' and length(scope) < 150) as contains_tbc,

        lower(worker_name) like '%example%'
        or lower(worker_email) like '%example%'
        or lower(employee_address) like '%example%'
        or lower(job_title) like '%example%'
        or lower(quote) like '%example%' as contains_example,

        lower(worker_name) like '%sample%'
        or lower(worker_email) like '%sample%'
        or lower(employee_address) like '%sample%'
        or lower(job_title) like '%sample%'
        or lower(quote) like '%sample%' as contains_sample,

        lower(worker_name) like '%fake%'
        or lower(worker_email) like '%fake%'
        or lower(employee_address) like '%fake%'
        or lower(job_title) like '%fake%'
        or lower(quote) like '%fake%'
        -- Restrict length to avoid inclusions of "fake" in legitimate job scopes
        or (lower(scope) like '%fake%' and length(scope) < 150) as contains_fake,

        lower(worker_name) like '%placeholder%'
        or lower(worker_email) like '%placeholder%'
        or lower(employee_address) like '%placeholder%'
        or lower(job_title) like '%placeholder%'
        -- Restrict length to avoid inclusions of "fake" in legitimate job scopes
            as contains_placeholder,

        lower(worker_email) like '%@deel%'
        or lower(worker_email) like '%@letsdeel%' as contains_deel_in_email

    --         Putting this rule on-reserve by commenting it out
    --         (worker_personal_email ilike '%' || company_name || '%' or worker_personal_email ilike '%' || replace(company_name, ' ') || '%')
    --         and length(worker_personal_email) >= 3 as contains_company_in_email

    from contracts

),

final as (

    select
        r.*,
        f.contract_id is not null as is_manually_reviewed_fake_contract,
        coalesce(
            r.contains_test
            or r.contains_tbd
            or r.contains_tbc
            or r.contains_example
            or r.contains_sample
            or r.contains_fake
            or r.contains_placeholder
            or r.contains_deel_in_email,
            --             or r.contains_company_in_email,
            false
        ) as is_probable_fake_contract
    from individual_rules as r
        left join {{ ref('fake_contracts_manual_review') }} as f
            on r.contract_id = f.contract_id

)

select *
from final
