select
    notedate::timestamp as date,
    '<https://deel.vitally.io/work/team/customers/' || accountid || '/notes/' || id || '|Note Link>' as url,
    regexp_replace(note, '<[^>]*>', '') as note
from raw.api.vitally_api_notes
where categoryid = 'bffe9043-761e-4ed6-bf84-37f63fd666df'