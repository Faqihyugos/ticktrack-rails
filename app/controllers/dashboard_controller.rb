class DashboardController < ApplicationController
  def index
    current_month = Time.current.beginning_of_month
    end_of_month = Time.current.end_of_month

    # Total tickets bulan ini
    @total_tickets = Ticket.where(created_at: current_month..end_of_month).count

    # Active tickets (bukan resolved)
    @active_tickets = Ticket.where(created_at: current_month..end_of_month)
                            .where.not(status: :resolved)
                            .count

    # Resolved tickets
    @resolved_tickets = Ticket.where(created_at: current_month..end_of_month)
                              .where(status: :resolved)
                              .count

    # Average resolution time (dalam jam)
    avg_time_seconds = Ticket.where(created_at: current_month..end_of_month)
                             .where(status: :resolved)
                             .where.not(completed_at: nil)
                             .average("EXTRACT(EPOCH FROM (completed_at - created_at))")
    
    @avg_resolution_time = avg_time_seconds ? (avg_time_seconds / 3600.0).round(1) : 0

    # Status distribution
    @status_distribution = {
      open: Ticket.where(created_at: current_month..end_of_month).where(status: :open).count,
      onprogress: Ticket.where(created_at: current_month..end_of_month).where(status: :onprogress).count,
      resolved: Ticket.where(created_at: current_month..end_of_month).where(status: :resolved).count,
      rejected: Ticket.where(created_at: current_month..end_of_month).where(status: :rejected).count
    }

    # Recent tickets
    @recent_tickets = Ticket.includes(:user)
                           .order(created_at: :desc)
                           .limit(10)
  end
end
