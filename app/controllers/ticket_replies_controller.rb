class TicketRepliesController < ApplicationController
  before_action :set_ticket

  # POST /tickets/:ticket_id/ticket_replies
  def create
    # Authorization: pastikan user biasa hanya bisa reply tiket miliknya
    if current_user.user_role == "user" && @ticket.user_id != current_user.id
      redirect_to @ticket, alert: "Anda tidak dapat mengakses tiket ini."
      return
    end

    @ticket_reply = @ticket.ticket_replies.build(ticket_reply_params)
    @ticket_reply.user = current_user

    ActiveRecord::Base.transaction do
      if @ticket_reply.save
        # Jika admin yang reply dan ada perubahan status
        if current_user.user_role == "admin" && params[:ticket_reply][:status].present?
          new_status = params[:ticket_reply][:status]
          @ticket.status = new_status
          @ticket.completed_at = (new_status == "resolved") ? Time.current : nil
          @ticket.save!
        end

        redirect_to @ticket, notice: "Balasan berhasil ditambahkan."
      else
        @ticket_replies = @ticket.ticket_replies.includes(:user).order(created_at: :asc)
        render "tickets/show", status: :unprocessable_entity
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    redirect_to @ticket, alert: "Terjadi kesalahan: #{e.message}"
  end

  # DELETE /tickets/:ticket_id/ticket_replies/:id
  def destroy
    @ticket_reply = @ticket.ticket_replies.find(params[:id])
    
    # Authorization: hanya admin atau pemilik reply yang bisa hapus
    unless current_user.user_role == "admin" || @ticket_reply.user_id == current_user.id
      redirect_to @ticket, alert: "Anda tidak dapat menghapus balasan ini."
      return
    end

    @ticket_reply.destroy!
    redirect_to @ticket, notice: "Balasan berhasil dihapus.", status: :see_other
  rescue ActiveRecord::RecordNotFound
    redirect_to @ticket, alert: "Balasan tidak ditemukan."
  end

  private

  def set_ticket
    @ticket = Ticket.find(params[:ticket_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to tickets_path, alert: "Tiket tidak ditemukan."
  end

  def ticket_reply_params
    params.require(:ticket_reply).permit(:content)
  end
end
