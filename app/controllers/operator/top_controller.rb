class Operator::TopController < ApplicationController
  def index
    if params[:from_station_id].present? && params[:to_station_id].present? && params[:from_station_id] == params[:to_station_id]
      flash.now[:alert] = "出発駅と到着駅には異なる駅を選択してください。"
      @runs_with_times = []
      render :index and return
    end

    if params[:date].present?
        @search_date_obj = Date.parse(params[:date])
        if @search_date_obj < Date.today
          flash.now[:alert] = "当日より前の日付は検索できません。"
          @runs_with_times = []
          render :index and return
        elsif @search_date_obj >= Date.today + 14.days
          flash.now[:alert] = "14日先以降の運行予定は表示できません。"
          @runs_with_times = []
          render :index and return
        end
    end

    is_searching = params[:date].present? || params[:from_station_id].present? || params[:to_station_id].present? || params[:departure_time].present? || params[:arrival_time].present?

    if is_searching
      @search_date = params[:date].presence || Date.today.to_s
      @search_date_obj ||= Date.parse(@search_date)
      query = Run.where("run_on >= ?", @search_date)
      @display_title = "#{@search_date} 以降の検索結果"
    else
      @search_date = Date.today.to_s
      @search_date_obj = Date.today
      query = Run.where(run_on: @search_date)
      @display_title = "本日（#{Date.today.strftime('%Y/%m/%d')}）の運行予定"
    end

    # (上り・下り判定はそのまま)
    if params[:from_station_id].present? && params[:to_station_id].present?
      from_st = Station.find_by(id: params[:from_station_id])
      to_st   = Station.find_by(id: params[:to_station_id])
      if from_st.id > to_st.id
        query = query.where(is_up: true)
      else
        query = query.where(is_up: false)
      end
    end

    dep_time_str = params[:departure_time].presence
    arr_time_str = params[:arrival_time].presence
    @runs_with_times = []

    query.includes(:run_type).each do |run|
      current_time = run.run_on.to_time + run.first_station_departure_at.seconds_since_midnight.seconds
      sections = Section.where(run_type: run.run_type)
      sections = run.is_up ? sections.order(section_order: :desc) : sections.order(section_order: :asc)

      first_station_id = run.is_up ? sections.first.to_station_id : sections.first.from_station_id
      
      station_departure_time = nil
      station_arrival_time = nil
      
      if params[:from_station_id].present?
        station_departure_time = current_time if first_station_id == params[:from_station_id].to_i
      else
        station_departure_time = current_time
      end

      sections.each do |sec|
        current_time += sec.required_time.minutes
        next_station_id = run.is_up ? sec.from_station_id : sec.to_station_id
        
        if params[:from_station_id].present? && next_station_id == params[:from_station_id].to_i
          station_departure_time = current_time
        end
        if params[:to_station_id].present? && next_station_id == params[:to_station_id].to_i
          station_arrival_time = current_time
        end
      end

      if params[:from_station_id].present? && params[:to_station_id].present?
        next unless station_departure_time && station_arrival_time && station_departure_time < station_arrival_time
      elsif params[:from_station_id].present?
        next unless station_departure_time
      elsif params[:to_station_id].present?
        next unless station_arrival_time
      end

      keep = true
      if run.run_on == @search_date_obj
        if dep_time_str
          search_base = Time.zone.parse("#{run.run_on} #{dep_time_str}")
          keep = false if station_departure_time < search_base
        elsif arr_time_str
          search_base = Time.zone.parse("#{run.run_on} #{arr_time_str}")
          keep = false if (station_arrival_time || current_time) < (search_base - 20.minutes)
        end
      end

      if keep
        @runs_with_times.push({
          run: run,
          departure_time: station_departure_time || current_time,
          arrival_time: station_arrival_time || current_time
        })
      end
    end

    if params[:arrival_time].present?
      @runs_with_times.sort_by! { |item| [item[:run].run_on, item[:arrival_time]] }
    else
      @runs_with_times.sort_by! { |item| [item[:run].run_on, item[:departure_time]] }
    end

    @runs_with_times = Kaminari.paginate_array(@runs_with_times).page(params[:page]).per(5)
  end
end