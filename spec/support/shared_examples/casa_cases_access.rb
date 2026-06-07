RSpec.shared_examples_for "casa_case access control" do
  it "renders a successful response" do
    get casa_case_url(casa_case)
    expect(response).to be_successful
  end

  it "fails across organizations" do
    other_org = build(:casa_org)
    other_case = create(:casa_case, casa_org: other_org)

    get casa_case_url(other_case)
    expect(response).to be_redirect
    expect(flash[:notice]).to eq("Sorry, you are not authorized to perform this action.")
  end
end

RSpec.shared_examples_for "casa case index for org-scoped role" do
  it "renders a successful response" do
    build_stubbed(:casa_case)
    get casa_cases_url
    expect(response).to be_successful
  end

  it "shows all my organization's cases" do
    volunteer_1 = create(:volunteer, casa_org: user.casa_org)
    volunteer_2 = create(:volunteer, casa_org: user.casa_org)
    create(:case_assignment, volunteer: volunteer_1)
    create(:case_assignment, volunteer: volunteer_2)

    get casa_cases_url

    expect(response.body).to include(volunteer_1.casa_cases.first.case_number)
    expect(response.body).to include(volunteer_2.casa_cases.first.case_number)
  end

  it "doesn't show other organizations' cases" do
    my_case_assignment = build(:case_assignment, casa_org: user.casa_org)
    different_org = build(:casa_org)
    not_my_case_assignment = build_stubbed(:case_assignment, casa_org: different_org)

    get casa_cases_url

    expect(response.body).to include(my_case_assignment.casa_case.case_number)
    expect(response.body).not_to include(not_my_case_assignment.casa_case.case_number)
  end
end

RSpec.shared_examples_for "denies casa case access" do |perform_request|
  it "denies access" do
    instance_exec(&perform_request)

    expect(response).to be_redirect
    expect(response).not_to be_successful
    expect(flash[:notice]).to eq("Sorry, you are not authorized to perform this action.")
  end
end
