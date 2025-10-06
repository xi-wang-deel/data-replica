-- stg_deel_public__guarantees.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as guarantees_id,
        contractid as contract_id,
        policyid as policy_id,
        case
            when
                answers[0]['contractor-agreement-reflecting-contractor-relation'] = 'Yes'
                and answers[1]['work-characteristic'] = 'None of the above'
                and answers[2]['decisions-freedom'] = 'Yes'
                and answers[3]['essential-work'] = 'No'
                then 'First 4 Questions Passed'
            else 'First 4 Questions Rejected'
        end as questionnaire_status,
        answers[0]['contractor-agreement-reflecting-contractor-relation']::text as question_one_answer,
        answers[1]['work-characteristic']::text as question_to_answer,
        answers[2]['decisions-freedom']::text as question_three_answer,
        answers[3]['essential-work']::text as question_four_answer,
        answers[4]['contractor-usage']::text as question_five_answer,
        answers[5]['employee-work-comparison']::text as question_six_answer,
        answers[6]['meetings']::text as question_seven_answer,
        answers[7]['majority-worker-time']::text as question_eight_answer,
        answers[8]['similar-work-with-company']::text as question_nine_answer,
        answers[9]['similar-nature-recent-work']::text as question_ten_answer,
        eligible as eligible,
        plan::text as plan,
        assessment as assessment,
        plannoticeperiod::timestamp_tz as plan_notice_period,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        "_meta/op" = 'd' as _fivetran_deleted
    from {{ source('deel_public_stream','guarantees') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
