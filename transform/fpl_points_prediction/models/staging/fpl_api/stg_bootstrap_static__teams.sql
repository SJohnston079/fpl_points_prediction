with 

teams_source as (
    select unnest(teams, max_depth := 2)
    from {{ source('fpl_api', 'bootstrap_static') }}
),

renamed as (
    select 
        -- ids
        cast(id as varchar)	as team_id,
        cast(code as varchar) as team_code,
        cast(pulse_id as varchar) as pulse_id,

         -- strings
        name as team_name,
        short_name,
        -- link_url, -- all empty currently

        --  numerics 
        played as games_played,
        win as games_won,
        draw as games_drawn,
        loss as games_lost,
        points,
        position,
        strength_overall_home,
        strength_overall_away,
        strength_attack_home,
        strength_attack_away,
        strength_defence_home,
        strength_defence_away,
        
        -- booleans
        unavailable as is_unavailable
        
        -- Currently all 'None'
        -- strength	JSON	YES	None	None	None
        -- team_division	JSON	YES	None	None	None
        -- form	JSON	YES	None	None	None
        

    
    from teams_source
)
    
select * from renamed