select *
from raw.salesforce.lead
where
    lead.lead_source is null
    and meeting_type_cp_c = 'Inbound Demo'
    and created_date = current_date - interval '1 days'