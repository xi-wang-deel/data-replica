-- int_mobility_cases

{{
  config(
    materialized = 'table',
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

cases as (
    select
        {{ dbt_utils.star(ref('stg_deel_mobility__cases'), relation_alias='c') }},
        t.case_type_friendly_name as case_type_name,
        coalesce(ld.document_type_id, c.visa_type_id) as document_type_id
    from
        {{ ref('stg_deel_mobility__cases') }} as c
        left join {{ ref('stg_deel_mobility__case_types') }} as t
            on c.case_type_id = t.case_type_id
        left join last_document as ld
            on c.case_id = ld.case_id
),

case_agents as ( --getting all the names of the Case team in the UI
    select
        cases.case_id,
        ae.name as ae_agent_name,
        gsc.name as gsc_agent_name,
        paralegal.name as paralegal_agent_name,
        attorney.name as attorney_agent_name,
        print_ship.name as print_ship_agent_name
    from cases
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

shipped_processes as (--getting every case that passed the application_shipped status. This is done so we can create a leader board for shipped cases per deel employee
    select
        ip.case_id,
        ip.shipped_by as shipping_agent_name,
        ip.shipped_at
    from {{ ref('int_mobility_shipped_cases') }} as ip
    qualify row_number() over (partition by ip.case_id order by ip.shipped_at desc) = 1 -- deduping and getting the latest status change
),

first_shipped_processes as (--getting every case that passed the application_shipped status. This is done so we can create a leader board for shipped cases per deel employee
    select
        ip.case_id,
        ip.shipped_by as shipping_agent_name,
        ip.shipped_at
    from {{ ref('int_mobility_shipped_cases') }} as ip
    qualify row_number() over (partition by ip.case_id order by ip.shipped_at asc) = 1 -- deduping and getting the first status change
),

application_case_types as (
    select distinct cases.case_type_id
    from
        cases
        left join {{ ref('stg_deel_mobility__processes') }} as processes
            on cases.case_id = processes.case_id
        left join {{ ref('stg_deel_mobility__process_types') }} as p_types
            on processes.process_type_id = p_types.process_type_id
    where contains(lower(p_types.process_type_friendly_name), 'application')
),

completed_cases as (
    select
        cases.case_id,
        cases.applicant_id,
        cases.created_at,
        cases.closed_at,
        cases.case_type_name,
        a_types.case_type_id is not null as is_application_case
    from
        cases
        left join application_case_types as a_types
            on cases.case_type_id = a_types.case_type_id
    where
        cases.new_case_id is null
        and
        cases.closure_reason_type is null
        and
        cases.closed_at is not null
),

previous_case as (
-- we want to get the last completed case by the case applicant
    select
        cases.case_id,
        completed_cases.case_id as previous_completed_case_id,
        completed_cases.closed_at,
        completed_cases.case_type_name,
        completed_cases.is_application_case
    from
        cases
        inner join completed_cases
            on
                cases.applicant_id = completed_cases.applicant_id
                and
                cases.created_at < completed_cases.created_at
    qualify row_number() over (partition by cases.case_id order by completed_cases.created_at desc) = 1
),

first_paid_invoice as (
    select
        processes.case_id,
        min(quotes.approved_at) as quote_approved_at,
        min(quotes.paid_at) as converted_at
    from
        {{ ref('int_mobility_process_quotes') }} as quotes
        left join {{ ref('stg_deel_mobility__processes') }} as processes
            on quotes.process_id = processes.process_id
    group by 1
),

case_tags as (
    select
        ct.case_id,
        boolor_agg(contains(ta.name, 'vendor')) as is_vendor,
        boolor_agg(ta.name = 'fast track') as is_fast_track
    from
        {{ ref('stg_deel_mobility__case_tags') }} as ct
        left join {{ ref('stg_deel_mobility__tags') }} as ta
            on ct.tag_id = ta.tag_id
    group by 1
),

vendor_tags as (
    select
        ct.case_id,
        listagg(ta.name, ', ') as vendor_name
    from
        {{ ref('stg_deel_mobility__case_tags') }} as ct
        left join {{ ref('stg_deel_mobility__tags') }} as ta
            on ct.tag_id = ta.tag_id
    where contains(ta.name, 'vendor')
    group by 1
),

sla_times as (
-- we want to get the median sla expected time since creation for cases divided by country, type and visa
    select
        c.country,
        c.case_type_name,
        coalesce(c.document_type_id, 'none') as document_type_id,
        median(datediff('hours', c.created_at, c.expected_completion_date)) as median_hours_to_sla,
        avg(datediff('hours', c.created_at, c.expected_completion_date)) as avg_hours_to_sla
    from
        cases as c
    group by
        1, 2, 3
),

last_public_note as (
-- we get the last note added for the client to see, this will tell us the last time they were updated
    select
        pr.case_id,
        nt.created_at,
        nt.message
    from
        {{ ref('int_mobility_notes') }} as nt
        left join {{ ref('stg_deel_mobility__processes') }} as pr
            on nt.process_id = pr.process_id
    where nt.note_type = 'EXTERNAL'
    qualify row_number() over (partition by pr.case_id order by nt.created_at desc) = 1
),

processes_purpose as (
    select
        case_id,
        listagg(distinct purpose) as case_purposes
    from {{ ref('stg_deel_mobility__processes') }}
    group by 1
),

process_status_awaiting_documents as (
    select
        process_id,
        count(process_status_id) as number_of_awaiting_documents_statuses
    from {{ ref('stg_deel_mobility__process_status_updates') }}
    where process_status_id in ('3446d62b-969a-4bde-b980-c216bee749d1') --awaiting_documents
    group by 1
),

petitions_ai as (
    select
        petition_ai_id,
        case_id
    from {{ ref('int_mobility_petitions_ai') }}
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
        cases.group_id,
        pr.profile_id as applicant_profile_id,
        hris.hris_profile_id as applicant_hris_profile_id,
        coalesce(pr.email, hris.email) as applicant_email,
        cases.old_process_id,
        cases.document_type_id,
        cases.draft_contract_oid,

        -- current process data
        cases.current_process_id,
        process.agent_id as current_process_assignee_id,
        process.process_type_name as current_process_type_name,
        process.process_status_name as current_process_status,
        process.agent as current_process_assignee,
        process.last_status_change_at as current_process_last_status_change_at,
        process.description as current_process_description,

        -- other case data
        cases.status,
        cases.case_type_name,
        ap_types.case_type_id is not null as is_application_case,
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
        completed.case_id is not null as is_completed,
        fpi.converted_at is not null as is_converted,
        fpi.quote_approved_at is not null as is_quote_approved,
        cases.applicant_id is not null as has_worker_signup,
        case
            when
                cases.case_type_name in ('PRE_HIRE_SPONSORSHIP_VISA_APPLICATION', 'PRE_HIRE_EOR_VISA_APPLICATION')
                and process.process_type_name = 'PRE_HIRE_ASSESSMENT'
                then false
            when cases.is_for_client then false
            else true
        end as is_worker_signup_expected,
        cases.group_id is not null as has_linked_cases,
        coalesce(ctag.is_vendor, false) as is_vendor,
        vtag.vendor_name,
        coalesce(ctag.is_fast_track, false) as is_fast_track,
        lpn.created_at is not null as has_external_note,
        purpose.case_purposes,
        psad.number_of_awaiting_documents_statuses,
        lpn.message as last_external_note,
        iff(pai.petition_ai_id is not null, true, false) as used_petition_ai,

        -- slas data
        cases.expected_completion_date,
        case
            when cases.closed_at is not null then cases.closed_at::date > cases.expected_completion_date
            else current_date > cases.expected_completion_date
        end as is_eta_breached,
        completed.closed_at::date < cases.expected_completion_date as is_completed_before_eta,
        datediff('days', cases.expected_completion_date, coalesce(cases.closed_at::date, current_date))
            as days_difference_to_expected_completion_date,
        slas.median_hours_to_sla,
        slas.avg_hours_to_sla,

        -- agents data
        agents.ae_agent_name,
        agents.gsc_agent_name,
        agents.paralegal_agent_name,
        agents.attorney_agent_name,
        agents.print_ship_agent_name,
        shipped.shipping_agent_name,
        f_shipped.shipping_agent_name as first_shipping_agent_name,

        -- new case data
        cases.new_case_id is not null as has_new_case,
        cases.new_case_id,
        new_case_types.case_type_name as new_case_type_name,

        -- previous completed case data
        previous.previous_completed_case_id is not null as has_previous_case,
        previous.previous_completed_case_id,
        previous.closed_at as previous_case_completed_at,
        previous.case_type_name as previous_completed_case_type_name,
        previous.is_application_case as is_previous_completed_case_application,

        -- region data
        cases.country,
        country.deel_region,
        country.sub_region,

        -- dates & times data
        shipped.shipped_at,
        f_shipped.shipped_at as first_shipped_at,
        greatest_ignore_nulls(lpn.created_at, cases.updated_at, process.last_status_change_at, process.updated_at) as last_client_updated_at,
        lpn.created_at as last_external_note_created_at,
        cases.created_at,
        cases.updated_at,
        cases.closed_at,
        cases.hidden_at,
        cases.deleted_at,
        completed.closed_at as completed_at,
        fpi.converted_at,
        fpi.quote_approved_at,
        datediff('days', cases.created_at, cases.closed_at) as days_to_close,
        datediff('days', last_client_updated_at, current_date()) as days_since_last_client_update

    from
        cases
        left join {{ ref('int_contracts') }} as contracts
            on cases.contract_oid = contracts.contract_oid
        left join {{ ref('stg_seeds_countries') }} as country
            on cases.country = country.alpha_2
        left join cases as new_case_types
            on cases.new_case_id = new_case_types.case_id
        left join last_document
            on cases.case_id = last_document.case_id
        left join {{ ref('int_mobility_processes') }} as process
            on cases.current_process_id = process.process_id
        left join {{ ref('stg_deel_public__profile') }} as pr
            on cases.applicant_id = pr.profile_uuid
        left join {{ ref('stg_deel_public__hris_profiles') }} as hris
            on cases.applicant_id = hris.hris_profile_oid
        left join case_agents as agents
            on cases.case_id = agents.case_id
        left join shipped_processes as shipped
            on cases.case_id = shipped.case_id
        left join first_shipped_processes as f_shipped
            on cases.case_id = f_shipped.case_id
        left join application_case_types as ap_types
            on cases.case_type_id = ap_types.case_type_id
        left join completed_cases as completed
            on cases.case_id = completed.case_id
        left join previous_case as previous
            on cases.case_id = previous.case_id
        left join first_paid_invoice as fpi
            on cases.case_id = fpi.case_id
        left join case_tags as ctag
            on cases.case_id = ctag.case_id
        left join vendor_tags as vtag
            on cases.case_id = vtag.case_id
        left join sla_times as slas
            on
                cases.case_type_name = slas.case_type_name
                and
                cases.country = slas.country
                and
                coalesce(cases.document_type_id, 'none') = slas.document_type_id
        left join last_public_note as lpn
            on cases.case_id = lpn.case_id
        left join processes_purpose as purpose
            on cases.case_id = purpose.case_id
        left join process_status_awaiting_documents as psad
            on cases.current_process_id = psad.process_id
        left join petitions_ai as pai
            on cases.case_id = pai.case_id
)

select *
from final
