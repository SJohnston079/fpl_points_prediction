WITH 

elements_source as (
    SELECT unnest(elements, recursive := true)
    FROM {{ source('fpl_api', 'bootstrap_static') }}
),

renamed as (
    select *
    from elements_source
)
    
select * from renamed