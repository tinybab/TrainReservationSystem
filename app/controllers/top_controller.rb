class TopController < ApplicationController
    def index
        session.delete(:last_search)
    end
end
