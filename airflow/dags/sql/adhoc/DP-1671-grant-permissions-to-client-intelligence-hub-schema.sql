use role useradmin;

-- deel_admin_panel_integration needs to be able to select from all objects
-- in outbound_integrations.dbt_client_intelligence_hub
grant usage on schema outbound_integrations.dbt_client_intelligence_hub
to role deel_admin_panel_integration;
grant select on all tables
in schema outbound_integrations.dbt_client_intelligence_hub
to role deel_admin_panel_integration;
grant select on all views
in schema outbound_integrations.dbt_client_intelligence_hub
to role deel_admin_panel_integration;
grant select on future tables
in schema outbound_integrations.dbt_client_intelligence_hub
to role deel_admin_panel_integration;
grant select on future views
in schema outbound_integrations.dbt_client_intelligence_hub
to role deel_admin_panel_integration;

grant usage on schema outbound_integrations.dbt_client_intelligence_hub
to role cloner;
grant select on future tables
in schema outbound_integrations.dbt_client_intelligence_hub
to role cloner;
grant select on future views
in schema outbound_integrations.dbt_client_intelligence_hub
to role cloner;

grant usage on schema outbound_integrations.dbt_client_intelligence_hub
to role deel_public;
grant select on future tables
in schema outbound_integrations.dbt_client_intelligence_hub
to role deel_public;
grant select on future views
in schema outbound_integrations.dbt_client_intelligence_hub
to role deel_public;

grant usage on schema outbound_integrations.dbt_client_intelligence_hub
to role developer;
grant select on future tables
in schema outbound_integrations.dbt_client_intelligence_hub
to role developer;
grant select on future views
in schema outbound_integrations.dbt_client_intelligence_hub
to role developer;

grant usage on schema outbound_integrations.dbt_client_intelligence_hub
to role restricted;
grant select on future tables
in schema outbound_integrations.dbt_client_intelligence_hub
to role restricted;
grant select on future views
in schema outbound_integrations.dbt_client_intelligence_hub
to role restricted;

grant usage on schema outbound_integrations.dbt_client_intelligence_hub
to role wiz_viewer;
grant select on future tables
in schema outbound_integrations.dbt_client_intelligence_hub
to role wiz_viewer;
grant select on future views
in schema outbound_integrations.dbt_client_intelligence_hub
to role wiz_viewer;


-- missing permissions for developer
grant usage on schema outbound_integrations.dbt_deel_admin_panel
to role developer;
grant select on all tables
in schema outbound_integrations.dbt_deel_admin_panel
to role developer;
grant select on all views
in schema outbound_integrations.dbt_deel_admin_panel
to role developer;
grant select on future tables
in schema outbound_integrations.dbt_deel_admin_panel
to role developer;
grant select on future views
in schema outbound_integrations.dbt_deel_admin_panel
to role developer;
