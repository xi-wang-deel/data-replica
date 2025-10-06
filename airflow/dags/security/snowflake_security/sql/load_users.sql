{% from 'vars.jinja' import warehouse_, users_table, users_active_view, run_id with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set users_table = users_table | default("placeholder") %}
{% set users_active_view = users_active_view | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}

use role monitoring;
use warehouse {{ warehouse_ }};

show users;


insert into {{ users_table }}
(
    name,
    created_on,
    login_name,
    display_name,
    first_name,
    last_name,
    email,
    mins_to_unlock,
    days_to_expiry,
    comment,
    disabled,
    must_change_password,
    snowflake_lock,
    default_warehouse,
    default_namespace,
    default_role,
    default_secondary_roles,
    ext_authn_duo,
    ext_authn_uid,
    mins_to_bypass_mfa,
    owner,
    last_success_login,
    expires_at_time,
    locked_until_time,
    has_password,
    has_rsa_public_key,
    run_id,
    run_timestamp
)
select
    "name",
    "created_on",
    "login_name",
    "display_name",
    "first_name",
    "last_name",
    "email",
    "mins_to_unlock",
    "days_to_expiry",
    "comment",
    "disabled",
    "must_change_password",
    "snowflake_lock",
    "default_warehouse",
    "default_namespace",
    "default_role",
    "default_secondary_roles",
    "ext_authn_duo",
    "ext_authn_uid",
    "mins_to_bypass_mfa",
    "owner",
    "last_success_login",
    "expires_at_time",
    "locked_until_time",
    "has_password",
    "has_rsa_public_key",
    '{{ run_id }}' as run_id,
    current_timestamp
from table(result_scan(last_query_id()));

select name as "name"
from {{ users_active_view }};
