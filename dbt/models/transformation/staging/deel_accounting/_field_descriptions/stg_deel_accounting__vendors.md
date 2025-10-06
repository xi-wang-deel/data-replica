
# stg_deel_accounting__vendors

{% docs stg_deel_accounting__vendors %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table is DEPRECATED, returning vendors of Xero V1 integration.  
Each vendor represents an individual (contractor or employee) associated with an invoice. Vendors are matched to employees either by email or manually using the People Match plugin.
{% enddocs %}

{% docs stg_deel_accounting__vendors__vendor_id %}
ID of the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__provider_id %}
ID of the provider for the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__team_id %}
ID of the team, referencing `public.teams.id`. Teams are a collection of people in a company e.g. a department or smaller - a team within a department.
{% enddocs %}

{% docs stg_deel_accounting__vendors__vendor_name %}
Name of the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__currency %}
Currency being used on the vendor.
{% enddocs %}

{% docs stg_deel_accounting__vendors__data %}
Categories information assigned to the vendor.
{% enddocs %}
