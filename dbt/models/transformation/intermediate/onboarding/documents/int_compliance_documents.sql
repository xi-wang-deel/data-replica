-- int_compliance_documents.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly']
  )
}}

with contract_files as (
    select
        cf.contract_file_id as file_id,
        cf.contract_id,
        contracts.contract_type,
        contracts.contract_type_main,
        contracts.contract_type_group,
        null as owner_profile_id,
        cr.contract_requirement_id as requirement_id,
        cr.deel_fillable_template_id,
        null as contractor_profile_id,

        --  booleans
        'contract' as file_type,

        -- file info fields
        cf.file_name,
        null as file_names,
        null as document_type,
        null as rejection_reason,
        null as status,
        null as update_notes,

        -- requirement fields
        cr.title,
        cr.country,
        cr.legal_status,
        cr.description,
        cr.type,
        cr.is_optional,
        cr.deel_fillable,
        cr.deel_fillable_test_mode_enabled,
        cr.template,
        cr.state,
        cr.is_required_for_payroll,
        cr.is_required_in_30_days,
        cr.is_obsolete,
        cr.exclude_for_global_payroll,
        cr.pages,

        -- date fields
        cf.created_at,
        cf.updated_at,
        null as approved_at
    from {{ ref('stg_deel_public__contract_requirements') }} as cr
        left join {{ ref('stg_deel_public__contract_files') }} as cf
            on cr.contract_requirement_id = cf.contract_requirement_id
        left join {{ ref('int_contracts') }} as contracts
            on cf.contract_id = contracts.contract_id
    where contracts.contract_type_main != 'gp'
),

latest_created_contract_per_contractor as (
    select
        worker_profile_id as profile_id,
        contract_id,
        contract_type,
        contract_type_group,
        contract_type_main,
        rank() over (partition by worker_profile_id order by created_at desc) as latest_created
    from {{ ref('int_contracts') }}
),

profile_related_info as (
    select
        c.worker_profile_id as profile_id,
        max(case when f.is_submitted = true then true end) as is_submitted_on_platform,
        max(case when f.custom_fillable_document_id is not null then true end) as is_custom_fillable_document
    from {{ ref('int_contracts') }} as c
        left join {{ ref('stg_deel_public__custom_fillable_documents') }} as f
            on c.contract_id = f.contract_id
    group by 1
),

contractor_files as (
    select
        ctf.file_id::string as file_id,
        c.contract_id,
        c.contract_type,
        c.contract_type_main,
        c.contract_type_group,
        null as owner_profile_id,
        ctf.requirement_id,
        cr.deel_fillable_template_id,
        ctf.profile_id as contractor_profile_id,

        --  booleans
        'contractor' as file_type,

        -- file info fields
        ctf.file_name,
        ctf.file_names,
        ctf.document_type,
        ctf.rejection_reason,
        ctf.status,
        ctf.update_notes,

        -- requirement fields
        cr.title,
        cr.country,
        cr.legal_status,
        cr.description,
        cr.type,
        cr.is_optional,
        cr.deel_fillable,
        cr.deel_fillable_test_mode_enabled,
        cr.template,
        cr.state,
        cr.is_required_for_payroll,
        cr.is_required_in_30_days,
        cr.is_obsolete,
        cr.exclude_for_global_payroll,
        cr.pages,

        -- date fields
        ctf.created_at,
        ctf.last_updated_at as updated_at,
        ctf.approved_at
    from {{ ref('stg_deel_public__contract_requirements') }} as cr
        left join {{ ref('stg_deel_public__contractor_files') }} as ctf
            on cr.contract_requirement_id = ctf.requirement_id
        left join latest_created_contract_per_contractor as c
            on ctf.profile_id = c.profile_id
    where
        c.latest_created = 1
        and c.contract_type_main != 'gp'
),

gp_files as (

    select
        ef.file_id,
        c.contract_id,
        c.contract_type,
        c.contract_type_main,
        c.contract_type_group,
        null as owner_profile_id,
        ef.requirement_id,
        cr.deel_fillable_template_id,
        c.profile_id as contractor_profile_id,

        --  booleans
        'gp' as file_type,

        -- file info fields
        null as file_name,
        ef.filenames as file_names,
        null as document_type,
        null as rejection_reason,
        null as status,
        null as update_notes,

        -- requirement fields
        cr.title,
        cr.country,
        cr.legal_status,
        cr.description,
        cr.type,
        cr.is_optional,
        cr.deel_fillable,
        cr.deel_fillable_test_mode_enabled,
        cr.template,
        cr.state,
        cr.is_required_for_payroll,
        cr.is_required_in_30_days,
        cr.is_obsolete,
        cr.exclude_for_global_payroll,
        cr.pages,

        -- date fields
        ef.created_at,
        ef.updated_at,
        null as approved_at
    from {{ ref('stg_deel_public__contract_requirements') }} as cr
        left join {{ ref('stg_deel_public__employees_files') }} as ef
            on cr.contract_requirement_id = ef.requirement_id
        left join {{ ref('stg_deel_employment__employees') }} as empl
            on ef.employee_external_id = empl.employee_id
        left join latest_created_contract_per_contractor as c
            on empl.profile_id = c.profile_id
    where
        c.latest_created = 1
        and c.contract_type_main = 'gp'
),

union_data as (

    select *
    from contract_files
    where file_id is not null

    union all

    select *
    from contractor_files
    where file_id is not null

    union all

    select *
    from gp_files
    where file_id is not null
),

rejection_log as (
    select
        profile_id,
        requirement_id,
        min(created_at) as rejected_at,
        count(distinct compliance_document_rejection_id) as count_file_rejections
    from {{ ref('stg_deel_public__compliance_documents_rejection_logs') }}
    group by 1, 2
),

first_rejection as (
    select

        profile_id,
        requirement_id,
        rejection_reason,
        rejection_message

    from {{ ref('stg_deel_public__compliance_documents_rejection_logs') }}
    qualify row_number() over (partition by profile_id, requirement_id order by created_at asc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['u.file_id', 'u.contract_id']) }} as unique_key,
        u.file_id,
        u.contract_id,
        u.contract_type,
        u.contract_type_main,
        u.contract_type_group,
        u.owner_profile_id,
        u.requirement_id,
        u.deel_fillable_template_id,
        u.contractor_profile_id,

        --  booleans
        contracts.is_shielded,

        -- fillable data

        ft.filename as fillable_template_name,
        fd.is_submitted as is_fillable_document_submitted,


        -- file info fields
        u.file_name,
        u.file_names,
        u.file_type,
        u.document_type as file_document_type,
        u.rejection_reason as file_rejection_reason,
        fr.rejection_reason as first_rejection_reason,
        fr.rejection_message as first_rejection_reason_message,
        frl.count_file_rejections,
        u.status as file_status,
        u.update_notes as file_update_notes,

        -- requirement fields
        u.title,
        u.country,
        u.legal_status,
        u.description,
        u.type,
        u.is_optional,
        u.deel_fillable,
        u.deel_fillable_test_mode_enabled,
        u.template,
        u.state,
        u.is_required_for_payroll,
        u.is_required_in_30_days,
        u.is_obsolete,
        u.exclude_for_global_payroll,
        u.pages,

        -- date fields
        u.created_at as file_created_at,
        u.updated_at as file_updated_at,
        u.approved_at as file_approved_at,
        frl.rejected_at as file_first_rejected_at,

        iff(u.created_at >= ft.created_at, true, false) as can_submit_on_platform,
        --need to take timestamp of when fillable template was created as opposed boolean fillable flag
        iff(file_created_at is null, false, true) as is_delivered,
        p.is_submitted_on_platform,
        p.is_custom_fillable_document,
        coalesce(u.deel_fillable_template_id is not null, false) as has_custom_fillable_template

    from union_data as u
        left join {{ ref('stg_deel_public__custom_fillable_documents') }} as fd
            on
                u.requirement_id = fd.requirement_id
                and u.contract_id = fd.contract_id
        left join {{ ref('stg_deel_public__custom_fillable_templates') }} as ft
            on u.deel_fillable_template_id = ft.custom_fillable_template_id
        left join profile_related_info as p
            on u.contractor_profile_id = p.profile_id
        left join rejection_log as frl
            on
                u.contractor_profile_id = frl.profile_id
                and u.requirement_id = frl.requirement_id
        left join first_rejection as fr
            on
                u.contractor_profile_id = fr.profile_id
                and u.requirement_id = fr.requirement_id
        left join {{ ref('int_contracts') }} as contracts
            on u.contract_id = contracts.contract_id
)

select *
from final
