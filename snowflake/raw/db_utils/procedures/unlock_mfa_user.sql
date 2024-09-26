use role sysadmin;
create schema raw.db_utils;

use role securityadmin;
grant usage on database raw to role useradmin;
grant usage on schema raw.db_utils to role useradmin;
grant create procedure on schema raw.db_utils to role useradmin;

use role useradmin;
create or replace procedure raw.db_utils.unlock_mfa_user (user_name varchar) 
    return table (result varchar) 
    language sql
    comment = 'This procedure sets the MINS_TO_BYPASS_MFA to 5 minutes. Should only be used when a user is locked out of DUO.' 
    execute as owner 
as 
declare 
    res resultset;
    sql varchar;
begin 
    sql:= 'ALTER USER ' || user_name || ' set MINS_TO_BYPASS_MFA = 5';
    res:= (
        execute immediate:sql
    );
    return table (res);
end;

use role securityadmin;
grant usage on schema raw.db_utils to role platform_developer;
grant usage on procedure raw.db_utils.unlock_mfa_user(varchar) to role platform_developer;