module eePsychometrics

using Statistics
using Distributions
using Random

include("simulate.jl")
include("ctt.jl")
include("reliability.jl")

export simulate_1pl,
    total_scores,
    mean_score,
    mean_scores,
    ctt_item_difficulty,
    ctt_item_discrimination,
    cronbach_alpha,
    kr20

end
