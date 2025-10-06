-- int_contract_onboarding_steps.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with employee_onboarding_steps_statuses as (

    select *
    from {{ ref('stg_deel_public__employee_onboarding_steps_statuses') }}
    where status = 'done'

),

final as (
    select
        coalesce(eos.contract_id, eor.contract_id) as contract_id,
        eos.eor_contract_id,
        max(case when eos.name = 'additional_details' then eos.status end) as additional_details_status,
        max(case when eos.name = 'additional_details' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as additional_details_completed_at,
        max(case when eos.name in ('add_bank_details', 'bank_details', 'payroll_and_compliance_info') then eos.status end) as bank_details_status,
        max(
            case
                when
                    eos.name in ('add_bank_details', 'bank_details', 'payroll_and_compliance_info') and eos.status = 'done'
                    then iff(eor.eor_contract_id is not null, coalesce(eos.ended_at, st.created_at), coalesce(st.created_at, eos.ended_at))
            end
        )
            as bank_details_completed_at,
        max(case when eos.name in ('upload_compliance_documents', 'compliance_docs') then eos.status end) as compliance_docs_status,
        max(
            case
                when eos.name in ('upload_compliance_documents', 'compliance_docs') and eos.status = 'done' then coalesce(st.created_at, eos.ended_at)
            end
        )
            as compliance_docs_completed_at,
        max(case when eos.name = 'deposit' then eos.status end) as deposit_status,
        max(case when eos.name = 'deposit' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end) as deposit_completed_at,
        max(case when eos.name = 'sexual_harassment_training' then eos.status end) as sexual_harassment_training_status,
        max(case when eos.name = 'sexual_harassment_training' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as sexual_harassment_training_completed_at,
        max(case when eos.name = 'sign_contract' then eos.status end) as sign_contract_status,
        max(case when eos.name = 'sign_contract' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as sign_contract_completed_at,
        max(case when eos.name in ('sign_up', 'create_employee_account') then eos.status end) as sign_up_status,
        max(case
            when eos.name in ('sign_up', 'create_employee_account') and eos.status = 'done'
                then iff(eor.eor_contract_id is not null, coalesce(eos.ended_at, st.created_at), coalesce(st.created_at, eos.ended_at))
        end) as sign_up_completed_at,
        max(case when eos.name = 'signing_bonus' then eos.status end) as signing_bonus_status,
        max(case when eos.name = 'signing_bonus' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as signing_bonus_completed_at,
        max(case when eos.name = 'verify_your_identity' then eos.status end) as verify_your_identity_status,
        max(case
            when eos.name = 'verify_your_identity' and eos.status = 'done'
                then iff(eor.eor_contract_id is not null, coalesce(eos.ended_at, st.created_at), coalesce(st.created_at, eos.ended_at))
        end)
            as verify_your_identity_completed_at,
        max(case when eos.name = 'sign_your_agreement' then eos.status end) as sign_your_agreement_status,
        max(case when eos.name = 'sign_your_agreement' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as sign_your_agreement_completed_at
    from {{ ref('stg_deel_public__employee_onboarding_steps') }} as eos
        left join employee_onboarding_steps_statuses as st
            on
                eos.employee_onboarding_step_id = st.employee_onboarding_step_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor
            on eos.eor_contract_id = eor.eor_contract_id
    group by 1, 2
)

select *
from final

-- pipeline_error : https://letsdeel.atlassian.net/browse/DR-29012
where contract_id is not null
