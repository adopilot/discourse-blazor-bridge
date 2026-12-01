# frozen_string_literal: true

RSpec.describe BlazorBridge do
  it "prihvata relativne putanje foruma" do
    %w[/t/123 /t/slug/123/4 /p/456 /c/robno/odbijenice/183 /u/admir /tag/tnc].each do |path|
      expect(BlazorBridge.valid_path?(path)).to eq(true), path
    end
  end

  it "odbija vanjske i opasne putanje" do
    ["https://evil.example/t/1", "//evil.example/t/1", "/admin/users", "/t/../admin", "t/1", "", nil, "/t/1\nx", "javascript:alert(1)"].each do |path|
      expect(BlazorBridge.valid_path?(path)).to eq(false), path.inspect
    end
  end
end
