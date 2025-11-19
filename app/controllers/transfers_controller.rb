# class TransfersController < ApplicationController
#   skip_forgery_protection 
#   def create
#     from_id = params[:from_id]
#     to_id   = params[:to_id]
#     amount  = params[:amount].to_i

#     ActiveRecord::Base.transaction do

#       from = Account.lock.find(from_id)
#       to   = Account.lock.find(to_id)

#       # わざと壊す
#       from.balance -= amount
#       from.save!                # ★ここまではDBに反映される

#       raise "意図的なエラー"    # ★ここで必ず落とす（to は更新されない）

#       to.balance   += amount
#       to.save!
#     end

#     render json: { from:, to: }
#   end
# end
class TransfersController < ApplicationController
  skip_forgery_protection 

  def create
    from_id = params[:from_id]
    to_id   = params[:to_id]
    amount  = params[:amount].to_i

    from = nil
    to   = nil

    ActiveRecord::Base.transaction do
      from = Account.lock.find(from_id)
      to   = Account.lock.find(to_id)


      # 「今の残高なら足りる」と判断するチェック
      # raise "残高不足" if from.balance < amount
      raise InsufficientBalanceError if from.balance < amount

      from.balance -= amount
      to.balance   += amount

      sleep 5  # 並行性を強調

      from.save!
      to.save!
    end

    render json: { from: from, to: to }
  end
end