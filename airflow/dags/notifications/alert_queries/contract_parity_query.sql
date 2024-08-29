with contracts_activity_dates as (

    select
        contract_id,
        contract_type_main,
        min(case when is_contract_created_on_date = true then date end) as created_at,
        min(case when is_worker_signature_completed_on_date = true then date end) as worker_signed_at,
        min(case when is_client_signature_completed_on_date = true then date end) as client_signed_at,
        min(case when is_first_day_of_work = true then date end) as start_date,
        min(case when is_terminated = true then date end) as termination_end_date,
        min(case when is_contract_ended_on_date = true then date end) as end_date,
        min(case when is_additional_docs_completed_on_date = true then date end) as additional_docs_submitted_date,
        min(case when is_bank_details_completed_on_date = true then date end) as bank_details_completed_date,
        min(case when is_compliance_docs_completed_on_date = true then date end) as compliance_docs_submitted_date,
        min(case when is_sign_up_completed_on_date = true then date end) as sign_up_date,
        min(case when is_worker_invited_on_date = true then date end) as invitation_date,
        min(case when is_last_day_of_work = true then date end) as last_date_of_work,
        min(case when is_last_day_of_login = true then date end) as last_login_date
    from TRANSFORMATION.CONTRACTS.INT_ALL_CONTRACTS_ACTIVITY
    group by 1,2

),

-- Filter out known cases of contracts missing from specific datasets
contracts_filtered as (

    select c.*
    from ANALYTICS.DBT_CONTRACTS.DIM_CONTRACTS as c
    left join TRANSFORMATION.DBT.CONTRACT_PARITY_KNOWN_EXCEPTIONS as k
    on c.contract_id = k.contract_id
    where k.contract_id is null

)


-- Add dummy subquery to make sure that the DAG runs and sends results at a regular interval.
-- Remove this once alert is properly deployed to a public channel.
select
    null as contract_id,
    'dummy' as mismatching_value,
    'dummy' as contract_type_main,
    null as dim_contracts_value,
    null as int_all_contracts_activity_value,
    null as dim_eor_contracts_value,
    null as peo_contracts_value

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'created_at' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.created_at::string as dim_contracts_value,
    act.created_at::string as int_all_contracts_activity_value,
    eor.created_at::string as dim_eor_contracts_value,
    peo.created_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.created_at::date, '2100-01-01'),
                 iff(c.end_date between c.created_at::date
                        and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                        coalesce(act.created_at, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.created_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.created_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'worker_signed_at' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.worker_signed_at::string as dim_contracts_value,
    act.worker_signed_at::string as int_all_contracts_activity_value,
    eor.employee_sign_ea_at::string as dim_eor_contracts_value,
    peo.worker_signed_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.worker_signed_at::date, '2100-01-01'),
                 iff(c.worker_signed_at between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.worker_signed_at, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.employee_sign_ea_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.worker_signed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'client_signed_at' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.client_signed_at::string as dim_contracts_value,
    act.client_signed_at::string as int_all_contracts_activity_value,
    eor.client_sign_sow_at::string as dim_eor_contracts_value,
    peo.client_signed_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.client_signed_at::date, '2100-01-01'),
                 iff(c.client_signed_at between c.created_at::date
                        and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                        coalesce(act.client_signed_at, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.client_sign_sow_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.client_signed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'start_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.start_date::string as dim_contracts_value,
    act.start_date::string as int_all_contracts_activity_value,
    eor.actual_start_date::string as dim_eor_contracts_value,
    peo.start_date::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.start_date::date, '2100-01-01'),
                 iff(c.start_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.start_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.actual_start_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.start_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'termination_end_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.termination_end_date::string as dim_contracts_value,
    act.termination_end_date::string as int_all_contracts_activity_value,
    eor.termination_end_date::string as dim_eor_contracts_value,
    peo.termination_end_date::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.termination_end_date::date, '2100-01-01'),
                 iff(c.end_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.termination_end_date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.termination_end_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.termination_end_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'end_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.end_date::string as dim_contracts_value,
    act.end_date::string as int_all_contracts_activity_value,
    eor.end_date::string as dim_eor_contracts_value,
    peo.end_date::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.end_date::date, '2100-01-01'),
                 iff(c.end_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.end_date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.end_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.end_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'missing_created_at' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.created_at::string as dim_contracts_value,
    act.created_at::string as int_all_contracts_activity_value,
    eor.created_at::string as dim_eor_contracts_value,
    peo.created_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where
    (c.contract_id is not null and c.created_at is null)
    or (act.contract_id is not null and act.created_at is null)
    or (eor.contract_id is not null and eor.created_at is null)
    or (peo.deel_contract_id is not null and peo.created_at is null)

union all

select
    coalesce(c.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'missing contract' as mismatching_value,
    coalesce(
        c.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.contract_id::string as dim_contracts_value,
    'N/A' as int_all_contracts_activity_value,
    eor.contract_id::string as dim_eor_contracts_value,
    peo.deel_contract_id::string as peo_contracts_value
from ANALYTICS.DBT_CONTRACTS.DIM_CONTRACTS as c
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
full outer join TRANSFORMATION.DBT.CONTRACT_PARITY_KNOWN_EXCEPTIONS as k
on c.contract_id = k.contract_id
where k.contract_id is null -- Remove all known exceptions
and (
    c.contract_id is null
    or (c.contract_type_main = 'eor' and eor.contract_id is null)
    or (c.contract_type_main = 'peo' and peo.deel_contract_id is null)
)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'additional_docs_submitted_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.additional_docs_submitted_date::string as dim_contracts_value,
    act.additional_docs_submitted_date::string as int_all_contracts_activity_value,
    eor.step_additional_details_completed_at::string as dim_eor_contracts_value,
    peo.step_additional_details_completed_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.additional_docs_submitted_date::date, '2100-01-01'),
                 iff(c.additional_docs_submitted_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.additional_docs_submitted_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.step_additional_details_completed_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.step_additional_details_completed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'bank_details_completed_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.bank_details_completed_date::string as dim_contracts_value,
    act.bank_details_completed_date::string as int_all_contracts_activity_value,
    eor.step_bank_details_completed_at::string as dim_eor_contracts_value,
    peo.step_bank_details_completed_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.bank_details_completed_date::date, '2100-01-01'),
                 iff(c.bank_details_completed_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.bank_details_completed_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.step_bank_details_completed_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.step_bank_details_completed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'compliance_docs_submitted_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.compliance_docs_submitted_date::string as dim_contracts_value,
    act.compliance_docs_submitted_date::string as int_all_contracts_activity_value,
    eor.step_compliance_docs_completed_at::string as dim_eor_contracts_value,
    peo.step_compliance_documents_completed_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.compliance_docs_submitted_date::date, '2100-01-01'),
                 iff(c.compliance_docs_submitted_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.compliance_docs_submitted_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.step_compliance_docs_completed_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.step_compliance_documents_completed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'invitation_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.invitation_date::string as dim_contracts_value,
    act.invitation_date::string as int_all_contracts_activity_value,
    eor.invitation_sent_at::string as dim_eor_contracts_value,
    peo.invitation_email_sent_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.worker_invited_at::date, '2100-01-01'),
                 iff(c.worker_invited_at between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.invitation_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor', coalesce(eor.invitation_sent_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo', coalesce(peo.invitation_email_sent_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'sign_up_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.sign_up_date::string as dim_contracts_value,
    act.sign_up_date::string as int_all_contracts_activity_value,
    eor.step_sign_up_completed_at::string as dim_eor_contracts_value,
    peo.step_sign_up_completed_at::string as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join ANALYTICS.DBT_EOR.DIM_EOR_CONTRACTS as eor
on c.contract_id = eor.contract_id
full outer join ANALYTICS.DBT_DEEL_PEO.PEO_CONTRACTS as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.sign_up_date::date, '2100-01-01'),
                 iff(c.sign_up_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.sign_up_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.step_sign_up_completed_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.step_sign_up_completed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id) as contract_id,
    'last_work_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main
    ) as contract_type_main,
    c.hris_termination_last_date_of_work::string as dim_contracts_value,
    act.last_date_of_work::string as int_all_contracts_activity_value,
    null as dim_eor_contracts_value,
    null as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.hris_termination_last_date_of_work::date, '2100-01-01'),
                 iff(c.hris_termination_last_date_of_work between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.last_date_of_work::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or act.contract_id is not null)

union all

select
    coalesce(c.contract_id, act.contract_id) as contract_id,
    'last_login_date' as mismatching_value,
    coalesce(
        c.contract_type_main, act.contract_type_main
    ) as contract_type_main,
    c.worker_last_login_at::string as dim_contracts_value,
    act.last_login_date::string as int_all_contracts_activity_value,
    null as dim_eor_contracts_value,
    null as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.worker_last_login_at::date, '2100-01-01'),
                 iff(c.worker_last_login_at between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.last_login_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or act.contract_id is not null)
