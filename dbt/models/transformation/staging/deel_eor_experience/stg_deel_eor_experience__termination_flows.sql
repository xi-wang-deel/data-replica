-- stg_deel_eor_experience__termination_flows.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with source as (
    select
        {{ dbt_utils.star(source('deel_eor_experience_stream', 'termination_flows'),
        except=['FEE_AND_ADJUSTMENTS_DATA', 'OFFBOARDING_PAYMENTS_DATA', 'UNENROLLMENT_DATA',
        'DEPOSIT_REFUND_DATA', 'OFF_CYCLE_DATA', 'CSM_REVIEW_DATA', 'MACHINE_INSTANCE',
        'RESIGNATION_DATA', 'END_DETAILS_DATA', 'LEGAL_REVIEW_DATA', 'EX_REVIEW_DATA',
        'DOCUMENTS_DATA', 'REQUEST_DATA', 'EMPLOYEE_SIGN_OFF_DATA', 'CLIENT_SIGN_OFF_DATA',
        'TERMINATION_NOTES']) }},
        parse_json(fee_and_adjustments_data) as fee_and_adjustments_data,
        parse_json(offboarding_payments_data) as offboarding_payments_data,
        parse_json(unenrollment_data) as unenrollment_data,
        parse_json(deposit_refund_data) as deposit_refund_data,
        parse_json(off_cycle_data) as off_cycle_data,
        parse_json(csm_review_data) as csm_review_data,
        parse_json(machine_instance) as machine_instance,
        parse_json(resignation_data) as resignation_data,
        parse_json(end_details_data) as end_details_data,
        parse_json(legal_review_data) as legal_review_data,
        parse_json(ex_review_data) as ex_review_data,
        parse_json(documents_data) as documents_data,
        parse_json(request_data) as request_data,
        parse_json(employee_sign_off_data) as employee_sign_off_data,
        parse_json(client_sign_off_data) as client_sign_off_data,
        parse_json(termination_notes) as termination_notes
    from
        {{ source('deel_eor_experience_stream', 'termination_flows') }}
    where "_meta/op" != 'd'
),

final as (
    select

        --primary key
        id as termination_id,

        --ids
        requester_id,
        ex_assignee_id,
        eor_contract_id,
        old_termination_id,
        xstate_template_id,
        resignation_template_id,
        trim(request_data['terminationImpactId'])::numeric as termination_impact_id,
        trim(request_data['customTerminationReasonId'])::numeric as custom_termination_reason_id,

        --strings
        null::varchar as prm_status,
        severance_state,
        final_invoice_type,
        pto_state,
        legal_fee_state,
        triggered_by,
        cancelled_by,
        type,
        status,
        machine_instance[
            'historyValue'
        ][
            'states'
        ][
            'ReviewPhase'
        ]['current']['CSMReview']::string as csm_review_step__status,
        machine_instance[
            'historyValue'
        ][
            'states'
        ][
            'ReviewPhase'
        ]['current']['LegalReview']::string as legal_review_step__status,
        machine_instance[
            'historyValue'
        ][
            'states'
        ]['DepositRefund']['current']::string as deposit_refund_step__status,
        machine_instance[
            'historyValue'
        ][
            'states'
        ]['EndDetails']['current']::string as end_details_step__status,
        documents_data['status']::string as documents_step__status,
        legal_review_data[
            'severanceType'
        ]::string as legal_review_step__severance_type,
        request_data['reason']::string as request_step__reason,
        request_data[
            'additionalReason'
        ]::varchar as request_step__additional_reason,
        request_data['reasonDetail']::string as request_step__reason_detail,
        request_data['severanceType']::string as request_step__severance_type,
        strip_null_value(client_sign_off_data['documentSharingMethodOnCountry'])::string as client_document_sharing_method_on_country,

        --numerics
        try_to_number(severance_amount::varchar) as severance_amount,
        try_to_number(pto_amount::varchar) as pto_amount,
        try_to_number(legal_fee_amount::varchar) as legal_fee_amount,
        request_data['timeOffUsedInDays']::string as time_off_used_in_days,
        try_to_number(request_data[
            'severanceAmount'
        ]::varchar) as request_step__severance_amount,

        --booleans
        is_sensitive,
        request_data['usedTimeOff']['isDeelPtoConfirmed']::boolean as is_deel_pto_confirmed,
        request_data['eligibleForRehire']::string as is_eligible_for_rehire,

        -- For is_employee_staying_with_deel, NULL means the employee did not check any option upon offboarding.
        -- In this case, we assume the worst-case scenario that the employee is leaving Deel.
        coalesce(request_data[
            'isEmployeeStayingWithDeel'
        ]::boolean, false) as is_employee_staying_with_deel,

        case
            when
                request_step__reason = 'EMPLOYEE_IS_MOVING_TO_ANOTHER_COUNTRY' and not is_employee_staying_with_deel then true
            when
                request_step__reason = 'EMPLOYEE_NOT_HAPPY_WITH_BENEFITS' then true
            when
                request_step__reason = 'EMPLOYEE_NOT_HAPPY_WITH_DEEL' then true
            when
                request_step__reason = 'EMPLOYEE_SWITCHING_TO_OTHER_EOR_PROVIDER' then true
            when
                request_step__reason = 'MOVING_EMPLOYEE_TO_INTERNAL_ENTITY' and (
                    request_step__additional_reason = 'MOVING_TO_INTERNAL_ENTITY_WITH_OTHER_PROVIDER' or request_step__additional_reason is null
                ) then true
            when
                request_step__reason = 'NO_LONGER_WISH_TO_WORK_WITH_DEEL' and request_step__additional_reason in (
                    'DISSATISFIED_WITH_DEEL_PRICING',
                    'DISSATISFIED_WITH_DEEL_PRODUCT',
                    'DISSATISFIED_WITH_DEEL_SERVICE'
                ) then true
            else false
        end as is_addressable,
        ex_review_data[
            'isCSMInputRequired'
        ]::boolean as ex_review_step__is_csm_input_required,
        ex_review_data[
            'isLegalInputRequired'
        ]::boolean as ex_review_step__is_legal_input_required,
        documents_data[
            'isEmployeeInformed'
        ]::boolean as documents_step__is_employee_informed,
        machine_instance[
            'event'
        ]['type']::string = 'MIGRATION_TRANSITION' as is_migrated,
        offboarding_payments_data[
            'severanceConfirmation'
        ]::boolean as offboarding_payments_step__is_severance_confirmed,
        coalesce(
            request_data['hasClientProvidedConsentToGetHired']::boolean, false
        ) as has_client_provided_consent_to_get_hired,
        strip_null_value(client_sign_off_data['documentsSentOffline'])::boolean as client_documents_sent_offline,
        strip_null_value(employee_sign_off_data['documentsSentOffline'])::boolean as employee_documents_sent_offline,

        strip_null_value(employee_sign_off_data['isEmployeeSignOffEnabledOnCountry'])::boolean as is_employee_sign_off_enabled_on_country,
        coalesce(strip_null_value(request_data['ptoAutoconfirmed'])::boolean, false) as is_pto_auto_confirmed,
        request_data['hasClientAcceptedResignationRequest']::boolean as has_client_accepted_resignation_request,
        coalesce(strip_null_value(request_data['isAutomatedResignationFlowEnabledOnCountry'])::boolean, false)
            as is_automated_resignation_flow_enabled_on_country,

        --dates
        desired_end_date::timestamp_ntz as desired_end_date,
        end_date::timestamp_ntz as end_date,

        --timestamps
        cancelled_at::timestamp_ntz as cancelled_at,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        null::timestamp as request_step__confirmed_at,
        ex_review_data[
            'confirmedAt'
        ]::timestamp as ex_review_step__confirmed_at,
        csm_review_data[
            'confirmedAt'
        ]::timestamp as csm_review_step__confirmed_at,
        legal_review_data[
            'confirmedAt'
        ]::timestamp as legal_review_step__confirmed_at,
        resignation_data[
            'confirmedAt'
        ]::timestamp as resignation_step__confirmed_at,
        end_details_data[
            'confirmedAt'
        ]::timestamp as end_details_step__confirmed_at,
        offboarding_payments_data[
            'confirmedAt'
        ]::timestamp as offboarding_payments_step__confirmed_at,
        offboarding_payments_data[
            'ptoTimeOffScheduledUntilEndDate'
        ]::integer as time_off_scheduled_until_end_date_hrx,
        documents_data[
            'confirmedAt'
        ]::timestamp as documents_step__confirmed_at,
        employee_sign_off_data[
            'confirmedAt'
        ]::timestamp as employee_sign_off__confirmed_at,
        unenrollment_data[
            'confirmedAt'
        ]::timestamp as unenrollment_step__confirmed_at,
        off_cycle_data[
            'confirmedAt'
        ]::timestamp as off_cycle_step__confirmed_at,
        case
            when
                fee_and_adjustments_data[
                    'confirmedAt'
                ] like '%\+00'
                then fee_and_adjustments_data[
                    'confirmedAt'
                ] || ':00'
            else fee_and_adjustments_data['confirmedAt']
        end::timestamp as fee_and_adjustments_step__confirmed_at,
        case
            when
                deposit_refund_data[
                    'confirmedAt'
                ] like '%\+00' then deposit_refund_data['confirmedAt'] || ':00'
            else deposit_refund_data['confirmedAt']
        end::timestamp as deposit_refund_step__confirmed_at,
        strip_null_value(request_data['ptoAutoconfirmedAt'])::timestamp as pto_auto_confirmed_at,
        request_data['clientSubmittedPtoAt']::timestamp as client_submitted_pto_at,
        request_data['timeOffScheduledUntilEndDate']::integer as time_off_scheduled_until_end_date_client,

        --semi structured data
        machine_instance,
        request_data,
        ex_review_data,
        csm_review_data,
        legal_review_data,
        resignation_data,
        end_details_data,
        offboarding_payments_data,
        documents_data,
        employee_sign_off_data,
        unenrollment_data,
        off_cycle_data,
        fee_and_adjustments_data,
        deposit_refund_data,
        request_data[
            'timeOffUsedDaysByYear'
        ]::string as request_step__time_off_used_in_days_by_year

    from source
    qualify row_number() over (partition by iff(status = 'CANCELLED', termination_id, eor_contract_id) order by created_at desc) = 1
)

select *
from final
