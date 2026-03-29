class RunsController < ApplicationController
    def index
        @car_type_ids = CarType.pluck(:name, :id).to_h

        if params[:from_station_id].present? && params[:commit].present?
            session[:last_search] = params.permit(:from_station_id, :to_station_id, :date, :departure_time, :arrival_time, :time_type).to_h
        elsif params[:from_station_id].blank? && session[:last_search].present?
            params.merge!(session[:last_search])
        end

        if params[:from_station_id].present? && params[:to_station_id].present? &&
            params[:date].present? && (params[:departure_time].present? || params[:arrival_time].present?)

            search_date = Date.parse(params[:date])

            if params[:from_station_id] == params[:to_station_id]
                flash.now[:alert] = "出発駅と到着駅には異なる駅を選択してください。"
                @runs_with_times = []
                render :index and return
            end

            if Date.parse(params[:date]) >= Date.today + 14.days
                flash.now[:alert] = "14日先の予約はできません。"
                @runs_with_times = []
                render :index and return
            end

            if search_date == Date.today
                search_time_str = params[:time_type] == "arrival" ? params[:arrival_time] : params[:departure_time]
                
                if search_time_str.present?
                    input_datetime = Time.zone.parse("#{params[:date]} #{search_time_str}")
                    
                    if input_datetime < Time.zone.now
                        flash.now[:alert] = "当日を選択した場合、現在時刻より前の時間は指定できません。"
                        @runs_with_times = []
                        render :index and return
                    end
                end
            end

            base_runs = Run.where("run_on >= ?", params[:date]).includes(:run_type, cars: :seats)
            @runs_with_times = []

            base_runs.each do |run|
          #上り・下りでの判定(ここの並び替えは時間の計算を正しく行うために！)
          if run.is_up
            sections = Section.where(run_type: run.run_type).order(section_order: :desc)
            first_station_id = sections.first.to_station_id
          else
            sections = Section.where(run_type: run.run_type).order(section_order: :asc)
            first_station_id = sections.first.from_station_id
          end

          base_departure_at = run.run_on.to_time + run.first_station_departure_at.seconds_since_midnight.seconds
          current_time_offset = 0
          departure_time = nil
          arrival_time = nil

          if first_station_id == params[:from_station_id].to_i
            departure_time = base_departure_at
          end

          #各区間の計算
          sections.each do |section|
            current_time_offset += section.required_time

            if run.is_up
              arrival_station_id = section.from_station_id
            else
              arrival_station_id = section.to_station_id
            end

            if arrival_station_id == params[:from_station_id].to_i
              departure_time = base_departure_at + current_time_offset.minutes
            elsif arrival_station_id == params[:to_station_id].to_i
              arrival_time = base_departure_at + current_time_offset.minutes
            end
          end

          if departure_time && arrival_time && departure_time < arrival_time
            keep = true
            
            if params[:time_type] == "departure" && params[:departure_time].present?
              search_base_time = Time.zone.parse("#{params[:date]} #{params[:departure_time]}")
              if departure_time < search_base_time
                keep = false
              end
              
            elsif params[:time_type] == "arrival" && params[:arrival_time].present?
              search_base_time = Time.zone.parse("#{params[:date]} #{params[:arrival_time]}")
              if arrival_time < (search_base_time - 20.minutes)
                keep = false
              end
            end

            if keep
              seat_statuses = {}
              ["指定席", "グリーン席", "ファビュラスルーム"].each do |type_name|
                type_id = @car_type_ids[type_name]
                seat_statuses[type_name] = run.seat_status_for(type_id)
              end
              @runs_with_times.push({
                run: run,
                departure_time: departure_time,
                arrival_time: arrival_time,
                seat_statuses: seat_statuses
              })
            end
          end
        end
      if @runs_with_times.present?

        if params[:time_type] == "arrival"
          @runs_with_times.sort_by! { |item| item[:arrival_time] }
        else
          @runs_with_times.sort_by! { |item| item[:departure_time] }
        end

        @runs_with_times = Kaminari.paginate_array(@runs_with_times)
                             .page(params[:page])
                             .per(5)
      end
    else
      @runs_with_times = []
      if params[:commit].present?
        flash.now[:alert] = "出発時間または到着時間のいずれかを入力してください"
        if params[:from_top]
          render "top/index"
        else
          render :index
        end
      end
    end
    end
end
