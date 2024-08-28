select
    created,
    category,
    u.USER_NAME,
    summary,
    objectitem,
    associateditems,
    changedvalues
from
RAW.API.JIRA_AUDIT_LOGS as l
left join TRANSFORMATION.STG_JIRA_DEEL.STG_JIRA_DEEL__USER as u
    on u.id = l.AUTHORACCOUNTID
where category in (
    'projects',
'workflows',
'applications',
'notifications',
'custom field context'
    )
and date_trunc('day', created) = current_date()-1
order by created asc
