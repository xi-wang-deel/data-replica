-- fact_mobility_cases

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_id',
    tags = ['hourly', 'mobility']
  )
}}

with last_document as (
-- we get the last document type id for every case
    select
        case_id,
        document_type_id
    from {{ ref('stg_deel_mobility__immigration_wallet_versions') }}
    qualify row_number() over (partition by case_id order by created_at desc) = 1
),

mobility_actions_base as ( --flattening data and getting required granularity
    select
        actions.action_id,
        actions.process_id,
        actions.user_type,
        actions.action_type,
        flattened_meta.value::string as form_name
    from
        {{ ref('stg_deel_mobility__actions') }} as actions,
        lateral flatten(input => actions.meta_data) as flattened_meta
    where
        flattened_meta.key = 'name'
        and actions.user_type in ('CLIENT', 'APPLICANT')
),

mobility_actions_final as ( --aggregating strings per case_id
    select
        cases.case_id,
        listagg(distinct actions.action_type, ', ') within group (order by actions.action_type) as action_types,
        listagg(distinct actions.user_type, ', ') within group (order by actions.user_type) as action_user_types,
        listagg(distinct actions.form_name, ', ') within group (order by actions.form_name) as action_form_names
    from {{ ref('stg_deel_mobility__cases') }} as cases
        left join {{ ref('stg_deel_mobility__processes') }} as process
            on cases.current_process_id = process.process_id
        left join mobility_actions_base as actions
            on process.process_id = actions.process_id
    group by 1
),

case_agents as ( --getting all the names of the Case team in the UI
    select
        cases.case_id,
        ae.name as ae_agent_name,
        gsc.name as gsc_agent_name,
        paralegal.name as paralegal_agent_name,
        attorney.name as attorney_agent_name,
        print_ship.name as print_ship_agent_name
    from {{ ref('stg_deel_mobility__cases') }} as cases
        left join {{ ref('int_profile') }} as ae
            on cases.ae_agent_id = ae.profile_uuid
        left join {{ ref('int_profile') }} as gsc
            on cases.gsc_agent_id = gsc.profile_uuid
        left join {{ ref('int_profile') }} as paralegal
            on cases.paralegal_agent_id = paralegal.profile_uuid
        left join {{ ref('int_profile') }} as attorney
            on cases.attorney_agent_id = attorney.profile_uuid
        left join {{ ref('int_profile') }} as print_ship
            on cases.print_ship_agent_id = print_ship.profile_uuid
),

shipped_processes as ( --getting every case that passed the application_shipped status. This is done so we can create a leader board for shipped cases per deel employee
    select
        processes.case_id,
        status_updates.updated_at as shipped_at
    from {{ ref('stg_deel_mobility__processes') }} as processes
        left join {{ ref('stg_deel_mobility__process_status_updates') }} as status_updates
            on processes.process_id = status_updates.process_id
        left join {{ ref('stg_deel_mobility__process_statuses') }} as process_statuses
            on status_updates.process_status_id = process_statuses.process_status_id
    where
        process_statuses.process_status_name in ('APPLICATION_SHIPPING', 'APPLICATION_SHIPPED')
    qualify row_number() over (partition by processes.case_id order by status_updates.updated_at desc) = 1 -- deduping and getting the latest status change
),

final as (
    select
        -- ids
        cases.case_id,
        cases.contract_oid,
        contracts.contract_id,
        cases.applicant_id,
        cases.applicant_name,
        cases.organization_id,
        cases.updated_by_id,
        cases.created_by_id,
        cases.paralegal_agent_id,
        process.gm_agent_id as current_process_assignee_id,
        pr.profile_id as applicant_profile_id,
        hris.hris_profile_id as applicant_hris_profile_id,
        coalesce(pr.email, hris.email) as applicant_email,

        -- new name for object visa/wav/via -> document
        coalesce(last_document.document_type_id, cases.visa_type_id) as document_type_id,
        cases.draft_contract_oid,
        cases.old_process_id,
        cases.current_process_id,

        -- other case data
        p_types.process_type_name as current_process_type_name,
        cases.status,
        types.case_type_name,
        cases.is_onboarding,
        cases.closure_reason_type,
        cases.closure_note,
        cases.origin,
        case
            when cases.hidden_at is not null or cases.deleted_at is not null then 'soft_delete'
            when cases.old_process_id is not null then 'migrated'
            else 'original'
        end as case_migration_status,
        cases.is_for_client,
        cases.shown_to_applicant_after_closure,
        cases.applicant_type,
        cases.salesforce_url,
        gm_prof.signature as current_process_assignee,
        case
            when cases.closed_at is null and cases.expected_completion_date < current_date then false
            when cases.closed_at > cases.expected_completion_date then false
            else true
        end as is_completed_before_eta,
        cases.applicant_id is not null as has_worker_signup,
        case
            when
                types.case_type_name in ('PRE_HIRE_SPONSORSHIP_VISA_APPLICATION', 'PRE_HIRE_EOR_VISA_APPLICATION')
                and p_types.process_type_name = 'PRE_HIRE_ASSESSMENT'
                then false
            when cases.is_for_client then false
            else true
        end as is_worker_signup_expected,
        actions.action_types,
        actions.action_user_types,
        actions.action_form_names,
        agents.ae_agent_name,
        agents.gsc_agent_name,
        agents.paralegal_agent_name,
        agents.attorney_agent_name,
        agents.print_ship_agent_name,
        shipped.shipped_at,

        -- new case data
        coalesce(cases.new_case_id is not null, false) as has_new_case,
        cases.new_case_id,
        new_case_types.case_type_name as new_case_type_name,

        -- region data
        cases.country,
        country.deel_region,
        country.sub_region,

        -- dates & times data
        cases.expected_completion_date,
        cases.created_at,
        cases.updated_at,
        cases.closed_at,
        cases.hidden_at,
        cases.deleted_at,
        datediff('days', cases.created_at, cases.closed_at) as days_to_close,
        datediff('days', cases.expected_completion_date, cases.closed_at) as days_difference_to_expected_completion_date

    from
        {{ ref('stg_deel_mobility__cases') }} as cases
        left join {{ ref('int_contracts') }} as contracts
            on cases.contract_oid = contracts.contract_oid
        left join {{ ref('stg_deel_mobility__case_types') }} as types
            on cases.case_type_id = types.case_type_id
        left join {{ ref('dim_country') }} as country
            on cases.country = country.alpha_2
        left join {{ ref('stg_deel_mobility__cases') }} as new_cases
            on cases.new_case_id = new_cases.case_id
        left join {{ ref('stg_deel_mobility__case_types') }} as new_case_types
            on new_cases.case_type_id = new_case_types.case_type_id
        left join last_document
            on cases.case_id = last_document.case_id
        left join {{ ref('stg_deel_mobility__processes') }} as process
            on cases.current_process_id = process.process_id
        left join {{ ref('stg_deel_mobility__process_types') }} as p_types
            on process.process_type_id = p_types.process_type_id
        left join {{ ref('stg_deel_public__profile') }} as gm_prof
            on process.gm_agent_id = gm_prof.profile_uuid
        left join {{ ref('stg_deel_public__profile') }} as pr
            on cases.applicant_id = pr.profile_uuid
        left join {{ ref('stg_deel_public__hris_profiles') }} as hris
            on cases.applicant_id = hris.hris_profile_oid
        left join mobility_actions_final as actions
            on cases.case_id = actions.case_id
        left join case_agents as agents
            on cases.case_id = agents.case_id
        left join shipped_processes as shipped
            on cases.case_id = shipped.case_id

)

select * from final
