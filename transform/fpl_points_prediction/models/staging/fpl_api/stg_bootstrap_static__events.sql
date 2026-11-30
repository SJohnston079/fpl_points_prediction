with 

events_source as (
    select unnest(events, max_depth := 2)
    from {{ source('fpl_api', 'bootstrap_static') }}
),


renamed as (
    select 
        -- ids
        cast(id as varchar) as gameweek_id,
        cast(highest_scoring_entry as varchar) as highest_scoring_fantasy_team_id,
        cast(most_selected as varchar) as most_selected_player_id,
        cast(most_transferred_in as varchar) as most_transferred_in_player_id,
        cast(top_element as varchar) as top_scoring_player_id, 
        cast(most_captained as varchar) as most_captained_player_id,
        cast(most_vice_captained as varchar) as most_vice_captained_player_id,

         -- strings
        name as gameweek_name,

        --  numerics 
        average_entry_score as average_fantasy_team_points, -- gameweek average points total
        highest_score as highest_fantasy_team_points, -- Score of the highest scoring manager id
        transfers_made,
        ranked_count as total_fantasy_teams_count, -- I am not certain, but think this is just the total number of fantasy teams as of the specified gameweek
        
        
        -- booleans
        finished as is_finished,
        data_checked as is_data_checked,
        is_previous as is_previous_gameweek,
        is_current as is_current_gameweek,
        is_next as is_next_gameweek,
        cup_leagues_created as has_any_cup_leagues_created,
        h2h_ko_matches_created as has_any_head_to_head_knockout_matches_created,
        can_enter as is_new_team_creation_possible,
        can_manage as is_team_management_possible,
        released as is_released,

        -- timestamps
        deadline_time as deadline_at
        -- deadline_time_game_offset -- I think that these 2 features are just the same as deadline time but in different representations
        -- deadline_time_epoch
        -- release_time -- Currently being read as JSON, as is all NULL. Also not sure what this means
        
        -- structs
        -- overrides
        -- chip_plays
        -- top_element_info	
        

    
    from events_source
)
    
select * from renamed