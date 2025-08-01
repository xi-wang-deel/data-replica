-- int_eor_perfect_onboarding_metric_calculations.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with speed as (
    select
        c.contract_oid,
        c.eor_signed_ea_at,
        datediff('days', c.sign_up_date, c.eor_signed_ea_at) as days_between_sign_up_deel_countersigned,
        o.has_mobility_visa or c.has_work_visa as has_visa
    from {{ ref('int_eor_contracts') }} as c
        left join {{ ref('int_eor_onboarding_obstacle_flags') }} as o
            on c.eor_contract_id = o.eor_contract_id
    where
        c.eor_signed_ea_at is not null --- onboarding completed
        and c.created_at > '2024-01-01'

),

start_date as (
    select
        e.contract_oid,
        count(
            distinct
            case
                when s.start_date_change_reason = 'EA countersignature after original start date'
                    then s.unique_key
            end
        ) as total_delayed_start_date,
        count(
            distinct
            case
                when
                    s.start_date_change_reason = 'Client Request / Amendment'
                    and s.start_date_pushed_at >= e.sign_up_date
                    and s.start_date_pushed_at <= e.eor_signed_ea_at
                    then s.unique_key
            end
        ) as total_client_requests
    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('int_eor_sow_start_date_changes') }} as s on e.eor_contract_id = s.eor_contract_id
    where e.eor_signed_ea_at is not null
    group by 1
),

zendesk as (
    select
        e.contract_oid,
        count(distinct case
            when
                z.custom_root_cause_support not in ('other__internal_email') -- exclude welcome email
                and req.worker_type = 'eor'
                and z.via_channel <> 'side_conversation'
                and z.form_name <> 'support internal requests'
                and z.status <> 'deleted'
                and z.created_at >= e.sign_up_date
                and z.created_at::date <= e.eor_signed_ea_at::date -- opened during onboarding
                then coalesce(root.root_ticket_id, z.ticket_id)
        end) as total_tickets_opened_by_eor_employee

    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('int_zendesk_support_deel__users') }} as submitter on e.worker_email = submitter.email
        left join {{ ref('int_zendesk_support_deel__tickets') }} as z on submitter.user_id = z.submitter_id
        left join {{ ref('int_zendesk_support_deel__users') }} as req on z.requester_id = req.user_id
        left join {{ ref('int_zendesk_support_deel__root_ticket_mapping') }} as root on z.ticket_id::string = root.ticket_id::string
    where e.eor_signed_ea_at is not null -- onboarding completed
    group by 1

),

conversations as (
    select
        e.contract_oid,
        count(distinct case
            when cs.chat_support_conversation_status = 'resolved'
                then ai.conversation_id
        end) as conversation_resolved_by_ai,
        count(distinct case
            when cs.chat_support_conversation_status <> 'resolved'
                then ai.conversation_id
        end) as conversation_not_resolved,
        count(distinct case
            when cs.is_escalated_without_ticket
                then ai.conversation_id
        end) as conversation_escalated_no_ticket,
        count(distinct case
            when cs.count_of_zendesk_tickets > 0
                then ai.conversation_id
        end) as conversation_escalated_with_ticket,
        count(distinct ai.conversation_id) as total_conversations,
        --- conversation_resolved_by_ai/total_conversations
        avg(ai.final_sat_score) as final_sat_score,
        count(distinct case when ai.is_negative_feedback then ai.conversation_id end) as total_negative_feedbacks
    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('int_deel_ai_conversation_messages') }} as ai
            on
                e.worker_profile_id = ai.profile_id
                and ai.message_type = 'ai'
        left join {{ ref('int_deel_ai_chat_support_conversation_statuses') }} as cs
            on ai.conversation_pk_id = cs.conversation_pk_id
    where
        e.eor_signed_ea_at is not null -- onboarding completed
        and ai.is_last_question_in_conversation
        and ai.user_category in ('chat_support_client', 'chat_support_other', 'chat_support_worker', 'deel_everywhere')
        and ai.worker_type = 'eor'
        -- and (zd_root_cause_domain_title ) = 'eor_onboarding'
        and ai.message_created_at >= e.sign_up_date
        and ai.message_created_at::date <= e.worker_signed_at::date
    group by 1
),

csat as (
    select
        e.contract_oid,
        count(distinct case
            when r.rating = 'bad'
                then r.review_id
        end) as bad_reviews,
        count(distinct case
            when r.rating = 'neutral'
                then r.review_id
        end) as neutral_reviews,
        count(distinct case
            when r.rating = 'good'
                then r.review_id
        end) as good_reviews
    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('stg_deel_public__product_reviews') }} as r on e.worker_profile_id = r.profile_id
    where
        e.eor_signed_ea_at is not null -- onboarding completed
        and r.action in ('fill_fillable_form', 'onboarding_process_completed', 'additional_details_input', 'amendment_completion')
    --- and e.created_at > current_date - interval '6 months'
    group by 1
),

nps as (
    select
        e.contract_oid,
        s.answer_label
    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('int_simplesat__hrx_nps_surveys') }} as s on e.worker_profile_id = s.profile_id
    where
        s.survey_name in ('Onboarding NPS')
        and s.previous_customer_session is null
),

redlines as (
    select
        e.contract_oid,
        count(distinct r.redline_request_id) as total_redlines
    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('int_eor_redline_requests') }} as r on e.eor_contract_id = r.eor_contract_id
    where
        e.eor_signed_ea_at is not null
        -- and r.created_at >= e.sign_up_date --- there are redlines created before sign up date --> remove?
        and r.created_at::date <= e.eor_signed_ea_at::date
        and r.redline_request_status <> 'CANCELLED'
    group by 1
    order by 2 desc
),

amendments as (
    select
        e.contract_oid,
        count(distinct f.contract_change_request_id) as total_amendments
    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('int_eor_amendment_flows') }} as f on e.eor_contract_id = f.eor_contract_id
        left join {{ ref('int_eor_amendment_flow_items') }} as i on f.amendment_id = i.amendment_flow_id
    where ((
        i.item = 'Start Date'
        and try_to_date(left(i.new_value, 16), 'dy mon dd yyyy') < try_to_date(i.previous_value)
    )  -- custom start date will not be included
    or i.item not in ('Start Date'))
    and e.eor_signed_ea_at is not null
    --- and f.created_at >= e.sign_up_date -- there are amendments created before sign up
    and f.created_at::date <= e.eor_signed_ea_at::date
    group by 1
    order by 2 desc
),

compliance_docs as (
    select
        e.contract_oid,
        count(c.unique_key) as total_doc_rejections
    from {{ ref('int_eor_contracts') }} as e
        left join {{ ref('base_eor_employee_onboarding_flows') }} as o on e.eor_contract_id = o.eor_contract_id
        left join {{ ref('base_eor_employee_onboarding_logs') }} as c on o.onboarding_id = c.onboarding_flow_id
    where
        c.event_name = 'EX reviewed and rejected Compliance Docs'
        and e.eor_signed_ea_at is not null
    group by 1
    order by 2 desc
),

final as (
    select
        s.contract_oid,
        -- date_trunc('month', s.eor_signed_ea_at) as month,
        s.eor_signed_ea_at,
        -- s.days_between_sign_up_deel_countersigned,
        case
            when not s.has_visa and s.days_between_sign_up_deel_countersigned <= 3 then 3
            when not s.has_visa and s.days_between_sign_up_deel_countersigned <= 6 then 2
            when not s.has_visa and s.days_between_sign_up_deel_countersigned > 6 then 1
            when s.has_visa and s.days_between_sign_up_deel_countersigned <= 7 then 3
            when s.has_visa and s.days_between_sign_up_deel_countersigned <= 10 then 2
            when s.has_visa and s.days_between_sign_up_deel_countersigned > 10 then 1
        end as speed_onboarding_duration,

        case
            when sd.total_delayed_start_date > 0 then 1
            when sd.total_client_requests > 0 then 2
            else 3
        end as speed_start_date_delayed,

        case
            when z.total_tickets_opened_by_eor_employee > 3 then 1
            when z.total_tickets_opened_by_eor_employee >= 1 then 2
            when z.total_tickets_opened_by_eor_employee = 0 or z.total_tickets_opened_by_eor_employee is null then 3
        end as support_opened_tickets,

        case
            when c.total_conversations is null then 0
            when c.conversation_resolved_by_ai / c.total_conversations < 0.4 then 1
            when c.conversation_resolved_by_ai / c.total_conversations < 0.75 then 2
            when c.conversation_resolved_by_ai / c.total_conversations >= 0.75 then 3
        end as support_ai_conv,

        case
            when c.final_sat_score <= 3 or c.total_negative_feedbacks > 0 then 1
            when c.final_sat_score < 4 and (c.total_negative_feedbacks is null or c.total_negative_feedbacks = 0) then 2
            when c.final_sat_score >= 4 and (c.total_negative_feedbacks is null or c.total_negative_feedbacks = 0) then 3
            when c.final_sat_score is null then 0
        end as support_ai_conv_feedback,

        case
            when csat.bad_reviews > 0 then 1
            when csat.neutral_reviews > 0 then 2
            when csat.good_reviews > 0 then 3
            when csat.good_reviews = 0 or csat.good_reviews is null then 0
        end as satisfaction_csat,

        case
            when nps.answer_label = 'Detractor' then 1
            when nps.answer_label = 'Passive' then 2
            when nps.answer_label = 'Promoter' then 3
            when nps.answer_label is null then 0
        end as satisfaction_nps,

        case
            when r.total_redlines > 1 then 1
            when r.total_redlines = 1 then 2
            when r.total_redlines = 0 or r.total_redlines is null then 3
        end as accuracy_redlines,

        case
            when a.total_amendments > 1 then 1
            when a.total_amendments = 1 then 2
            when a.total_amendments = 0 or a.total_amendments is null then 3
        end as accuracy_amendments,

        case
            when cd.total_doc_rejections > 1 then 1
            when cd.total_doc_rejections = 1 then 2
            when cd.total_doc_rejections = 0 or cd.total_doc_rejections is null then 3
        end as accuracy_doc_rejections,

        (speed_onboarding_duration * 0.7 + speed_start_date_delayed * 0.3) as speed_score,

        case
            when support_ai_conv = 0 and support_ai_conv_feedback = 0 then support_opened_tickets
            else support_opened_tickets * 0.7 + support_ai_conv * 0.15 + support_ai_conv_feedback * 0.15
        end as support_score,

        case
            when satisfaction_csat = 0 then satisfaction_nps
            when satisfaction_nps = 0 then satisfaction_csat
            else (satisfaction_csat * 0.5 + satisfaction_nps * 0.5)
        end as satisfaction_score,

        (accuracy_redlines + accuracy_amendments + accuracy_doc_rejections) / 3.00 as accuracy_score,

        case
            when satisfaction_score = 0 then (speed_score + support_score + accuracy_score) / 3.00
            else 0.25 * speed_score + 0.25 * support_score + 0.25 * satisfaction_score + 0.25 * accuracy_score
        end as final_score,

        case
            when satisfaction_score > 0 then least(speed_score, support_score, satisfaction_score, accuracy_score)
            when satisfaction_score = 0 then least(speed_score, support_score, accuracy_score)
        end as final_score_based_on_worst_category

    from speed as s
        left join start_date as sd on s.contract_oid = sd.contract_oid
        left join zendesk as z on s.contract_oid = z.contract_oid
        left join conversations as c on s.contract_oid = c.contract_oid
        left join csat on s.contract_oid = csat.contract_oid
        left join nps on s.contract_oid = nps.contract_oid
        left join redlines as r on s.contract_oid = r.contract_oid
        left join amendments as a on s.contract_oid = a.contract_oid
        left join compliance_docs as cd on s.contract_oid = cd.contract_oid
)

select *
from final
