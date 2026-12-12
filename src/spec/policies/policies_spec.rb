require "rails_helper"

# Access matrix: which role may do what. `nil` = not signed in.
RSpec.describe "Policies" do
  let(:users) do
    {
      admin: create_user(:admin),
      user: create_user(:user),
      guest_role: create_user(:guest),
      anonymous: nil
    }
  end

  def allowed_roles(policy_class, record, action)
    users.select { |_, u| policy_class.new(u, record).public_send(action) }.keys
  end

  {
    [ConfigurationPolicy, :configuration, :index?] => %i[admin],
    [GeneratorPolicy, :generator, :index?] => %i[admin user],
    [MetaInformationPolicy, :meta_information, :index?] => %i[admin user],
    [TestServer::WhoisRequestPolicy, TestServer::WhoisRequest, :create?] => %i[admin user],
    [TestServer::WhoisRequestPolicy, TestServer::WhoisRequest, :new?] => %i[admin user],
    [TestServer::DnsRequests::HostNamePolicy, TestServer::DnsRequests::HostName, :new?] => %i[admin user],
    [TestServer::DnsRequests::IpAddressPolicy, TestServer::DnsRequests::IpAddress, :create?] => %i[admin user],
    [TestServer::FileDownloadPolicy, TestServer::FileDownload, :index?] => %i[admin user anonymous],
    [TestServer::FileDownloadPolicy, TestServer::FileDownload, :show?] => %i[admin user anonymous],
    [TestServer::FileDownloadPolicy, TestServer::FileDownload, :by_label?] => %i[admin user guest_role anonymous],
    [TestServer::FileDownloadPolicy, TestServer::FileDownload, :new?] => %i[admin user],
    [TestServer::FileDownloadPolicy, TestServer::FileDownload, :edit?] => %i[admin user],
    [TestServer::FileDownloadPolicy, TestServer::FileDownload, :destroy?] => %i[admin user],
    [UserPolicy, User, :index?] => %i[admin],
    [UserPolicy, User, :show?] => %i[admin],
    [UserPolicy, User, :new?] => %i[admin],
    [UserPolicy, User, :edit?] => %i[admin],
    [UserPolicy, User, :destroy?] => %i[admin],
    [UserPolicy, User, :toggle_approve?] => %i[admin],
    [UserPolicy, User, :toggle_removable?] => %i[admin]
  }.each do |(policy, record, action), expected|
    it "#{policy}##{action} allows #{expected.join(", ")}" do
      expect(allowed_roles(policy, record, action)).to match_array expected
    end
  end

  it "denies everything in the base policy" do
    policy = ApplicationPolicy.new(users[:admin], Object.new)

    expect(%i[index? show? new? create? edit? update? destroy?].map { |a| policy.public_send(a) }).to all(be false)
  end
end
