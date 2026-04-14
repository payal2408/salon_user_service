class User < ApplicationRecord
  has_secure_password

  ROLES = %w[customer staff salon_owner admin].freeze

  # Validations
  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, :last_name, presence: true, length: { maximum: 50 }
  validates :role, inclusion: { in: ROLES }
  validates :phone,
            format: { with: /\A\+?[\d\s\-(). ]{7,20}\z/ },
            allow_blank: true

  # Scopes
  scope :active,   -> { where(active: true) }
  scope :by_role,  ->(role) { where(role: role) }

  # Callbacks
  before_save :downcase_email

  def full_name
    "#{first_name} #{last_name}"
  end

  def admin?
    role == 'admin'
  end

  def salon_owner?
    role == 'salon_owner'
  end

  def staff?
    role == 'staff'
  end

  def customer?
    role == 'customer'
  end

  private

  def downcase_email
    self.email = email.downcase
  end
end
