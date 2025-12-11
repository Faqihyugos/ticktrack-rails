class TicketsController < ApplicationController
  before_action :set_ticket, only: [:show, :edit, :update, :destroy]

  # GET /tickets
  def index
    @tickets = Ticket.includes(:user).order(created_at: :desc)
    
    # Filter berdasarkan search
    if params[:search].present?
      @tickets = @tickets.where("code LIKE ? OR title LIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Filter berdasarkan status
    if params[:status].present?
      @tickets = @tickets.where(status: params[:status])
    end
    
    # Filter berdasarkan priority
    if params[:priority].present?
      @tickets = @tickets.where(priority: params[:priority])
    end
    
    # Jika user biasa, hanya tampilkan tiket miliknya
    if current_user.user_role == "user"
      @tickets = @tickets.where(user_id: current_user.id)
    end
  end

  # GET /tickets/:id
  def show
    # Authorization: user biasa hanya bisa lihat tiket miliknya
    if current_user.user_role == "user" && @ticket.user_id != current_user.id
      redirect_to tickets_path, alert: "Anda tidak dapat mengakses tiket ini."
      return
    end
    
    @ticket_replies = @ticket.ticket_replies.includes(:user).order(created_at: :asc)
  end

  # GET /tickets/new
  def new
    @ticket = Ticket.new
  end

  # POST /tickets
  def create
    @ticket = current_user.tickets.build(ticket_params)
    @ticket.code = "TIC-#{rand(10000..99999)}"
    @ticket.status = :open # Default status
    
    if @ticket.save
      redirect_to @ticket, notice: "Ticket berhasil dibuat."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /tickets/:id/edit
  def edit
    # Authorization: user biasa hanya bisa edit tiket miliknya
    if current_user.user_role == "user" && @ticket.user_id != current_user.id
      redirect_to tickets_path, alert: "Anda tidak dapat mengakses tiket ini."
    end
  end

  # PATCH/PUT /tickets/:id
  def update
    # Authorization
    if current_user.user_role == "user" && @ticket.user_id != current_user.id
      redirect_to tickets_path, alert: "Anda tidak dapat mengakses tiket ini."
      return
    end
    
    if @ticket.update(ticket_params)
      redirect_to @ticket, notice: "Ticket berhasil diupdate."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /tickets/:id
  def destroy
    # Authorization: hanya admin atau pemilik yang bisa hapus
    if current_user.user_role == "user" && @ticket.user_id != current_user.id
      redirect_to tickets_path, alert: "Anda tidak dapat menghapus tiket ini."
      return
    end
    
    @ticket.destroy!
    redirect_to tickets_url, notice: "Ticket berhasil dihapus.", status: :see_other
  end

  private

  def set_ticket
    @ticket = Ticket.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to tickets_path, alert: "Tiket tidak ditemukan."
  end

  def ticket_params
    params.require(:ticket).permit(:title, :description, :status, :priority)
  end
end