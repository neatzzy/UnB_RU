World(ActiveSupport::Testing::TimeHelpers)

# Sem o travel_back, um travel_to feito em um cenário continuaria valendo
# nos cenários seguintes.
After { travel_back }
