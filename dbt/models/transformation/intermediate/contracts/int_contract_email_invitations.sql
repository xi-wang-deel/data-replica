-- int_contract_email_invitations.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with aws_emails as (
    select
        lower(email_address) as invited_worker_email,
        email_template_name,
        email_created_at as worker_invited_at
    from {{ ref('stg_aws_emails') }}
    where
        email_template_name in (
            'PEO_EMPLOYEE_SIGNUP_INVITATION',
            'DIRECT_EMPLOYEE_SIGNUP_INVITATION',
            'DIRECT_EMPLOYEE_SIGNUP_INVITATION_KLARNA_SPECIFIC',
            'GP_EMPLOYEE_ACTIVATE_ACCOUNT'
        )
),

contract_events as (

    select
        contract_id,
        email_address as invited_worker_email,
        payload_type as email_template_name,
        created_at as worker_invited_at
    from {{ ref('stg_deel_public__contract_events') }}
    where
        type = 'EMAIL_SENT'
        and payload_type in (
            'PEO_EMPLOYEE_SIGNUP_INVITATION',
            'PEO_GENERAL_ONBOARDING',
            'DIRECT_EMPLOYEE_SIGNUP_INVITATION',
            'DIRECT_EMPLOYEE_SIGNUP_INVITATION_KLARNA_SPECIFIC',
            'GP_EMPLOYEE_ACTIVATE_ACCOUNT'
        )
),

ic_contract_action_events as (

    select
        contract_id,
        invited_contractor_email,
        invited_client_email,
        created_at as email_invitation_sent_at
    from {{ ref('int_contract_action_events') }}
    where event_action = 'INVITE_CONTRACTOR'

),

ic_invitations as (

    select
        c.contract_id,
        c.invited_contractor_email as invited_worker_email,
        c.invited_client_email,
        min(worker.email_invitation_sent_at) as worker_invited_at,
        min(client.email_invitation_sent_at) as client_invited_at
    from {{ ref('stg_deel_public__contract') }} as c
        left join ic_contract_action_events as worker
            on
                c.contract_id = worker.contract_id
                and c.invited_contractor_email = worker.invited_contractor_email
        left join ic_contract_action_events as client
            on
                c.contract_id = client.contract_id
                and c.invited_client_email = client.invited_client_email
    where c.contract_type_main = 'ic'
    group by 1, 2, 3

),

eor_invitations as (

    select
        ec.contract_id,
        empc.invited_contractor_email as invited_worker_email,
        empc.data['invitationSentDate']::datetime as worker_invited_at
    from {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__contract') }} as empc
            on ec.employee_contract_id = empc.contract_id

),

gp_invitations as (

    select
        c.contract_id,
        min_by(coalesce(ce.invited_worker_email, c.invited_contractor_email, p.email), coalesce(ce.worker_invited_at, aws.worker_invited_at))
            as invited_worker_email,
        min(coalesce(ce.worker_invited_at, aws.worker_invited_at)) as worker_invited_at
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join contract_events as ce
            on
                c.contract_id = ce.contract_id
                and ce.email_template_name in (
                    'DIRECT_EMPLOYEE_SIGNUP_INVITATION', 'DIRECT_EMPLOYEE_SIGNUP_INVITATION_KLARNA_SPECIFIC', 'GP_EMPLOYEE_ACTIVATE_ACCOUNT'
                )
        left join aws_emails as aws
            on
                coalesce(c.invited_contractor_email, p.email) = aws.invited_worker_email
                and aws.email_template_name in (
                    'DIRECT_EMPLOYEE_SIGNUP_INVITATION', 'DIRECT_EMPLOYEE_SIGNUP_INVITATION_KLARNA_SPECIFIC', 'GP_EMPLOYEE_ACTIVATE_ACCOUNT'
                )
    where c.contract_type_main = 'gp'
    group by 1

),

peo_invitations as (

    select
        c.contract_id,
        -- For PEO, the invited worker email is actually stored under invited_client_email
        min_by(coalesce(ce.invited_worker_email, c.invited_client_email, p.email), coalesce(ce.worker_invited_at, aws.worker_invited_at))
            as invited_worker_email,
        min(coalesce(ce.worker_invited_at, aws.worker_invited_at)) as worker_invited_at
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join contract_events as ce
            on
                c.contract_id = ce.contract_id
                and ce.email_template_name in ('PEO_EMPLOYEE_SIGNUP_INVITATION', 'PEO_GENERAL_ONBOARDING')
        left join aws_emails as aws
            on
                coalesce(c.invited_contractor_email, p.email) = aws.invited_worker_email
                and aws.email_template_name = 'PEO_EMPLOYEE_SIGNUP_INVITATION'
    where c.contract_type_main = 'peo'
    group by 1

),

hris_invitations as (

    select
        c.contract_id,
        min_by(p.email, emp.invitation_send_at) as invited_worker_email,
        min(emp.invitation_send_at) as worker_invited_at
    from {{ ref('stg_deel_public__hris_employments') }} as emp
        left join {{ ref('stg_deel_public__hris_profiles') }} as p
            on emp.hris_profile_id = p.hris_profile_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on emp.contract_oid = c.contract_oid
    where
        c.contract_type_main = 'hris'
        and emp.invitation_send_at is not null
    group by 1

),

final as (

    select
        contract_id,
        invited_worker_email,
        invited_client_email,
        worker_invited_at,
        client_invited_at
    from ic_invitations

    union all

    select
        contract_id,
        invited_worker_email,
        null as invited_client_email,
        worker_invited_at,
        null as client_invited_at
    from eor_invitations

    union all

    select
        contract_id,
        invited_worker_email,
        null as invited_client_email,
        worker_invited_at,
        null as client_invited_at
    from gp_invitations

    union all

    select
        contract_id,
        invited_worker_email,
        null as invited_client_email,
        worker_invited_at,
        null as client_invited_at
    from peo_invitations

    union all

    select
        contract_id,
        invited_worker_email,
        null as invited_client_email,
        worker_invited_at,
        null as client_invited_at
    from hris_invitations

)

select *
from final
