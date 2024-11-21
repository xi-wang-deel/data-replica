with terminations as (
select
    ec.organization_id,
    do.csm,
    array_construct(r.slack_user_id, m.slack_user_id) as slack_user_ids,
    ec.organization_name,
    ec.termination_requested_at,
    ec.termination_request_step__reason,
    ec.eor_contract_id,
    ec.employee_contract_admin_dash_link
from
    analytics.eor.dim_eor_contracts as ec
    left join analytics.core.dim_organization as do
        on ec.organization_id = do.organization_id
    left join analytics.data_internal.dim_deel_org_chart_relationships as r
        on r.deel_work_email = do.csm_email
    left join analytics.data_internal.dim_deel_org_chart_relationships as m
        on m.deel_work_email = r.manager_deel_work_email
where ec.is_termination_in_progress = 1
and ec.termination_is_addressable = true
and ec.termination_requested_at::date = current_date - interval '1 day'
and do.csm is not null

),

gs as (
select
    organization_id,
    iff(is_escalation=true or has_the_issue_been_escalated=true or lower(type_name) = 'client escalation', true, false) as has_issue_been_escalated,
    case when lower(type_name) in ('addressable contract cancellation', 'non-addressable contraction')
      or lower(subject) in ('risk', 'csm churn', 'termination 1 eor', 'terminating 1 eor')
      or subject ilike any ('%churn%', '%contraction%', '%termination%', '%own entity%', '%resignation%')
     then subject
     else 'false'
    end as relevant_gs_note
from analytics.customer_success.gainsight_activity_timeline
where created_date > dateadd('month', -3, current_date())

),

orgs_with_unescalated_termination as (
select
    organization_id,
    array_unique_agg(relevant_gs_note) as notes_array,
    array_unique_agg(has_issue_been_escalated) as escalation_array

from gs
group by 1
having (count(case when relevant_gs_note <> 'false' then 1 end) = 0 and max(has_issue_been_escalated) = false)


)

select
    t.organization_id,
    t.organization_name,
    t.csm,
    t.slack_user_ids,
    t.termination_requested_at,
    t.eor_contract_id,
    t.termination_request_step__reason,
    t.employee_contract_admin_dash_link

from
    terminations as t
    inner join orgs_with_unescalated_termination as gs
        on gs.organization_id = t.organization_id
