require "gem_bench/jersey"

require "method_source"

RSpec.describe GemBench::Jersey do
  let(:args) do
    {
      gem_name: gem_name,
      trades: trades,
      metadata: metadata,
      verbose: verbose
    }
  end
  let(:gem_name) { "method_source" }
  let(:old_namespace) { "MethodSource" }
  let!(:alphabet) { "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
  let(:donned_namespace) { "#{alphabet[rand(26)]}#{alphabet[rand(26)].downcase}#{alphabet[rand(26)].downcase}#{alphabet[rand(26)]}#{alphabet[rand(26)].downcase}#{alphabet[rand(26)].downcase}#{alphabet[rand(26)]}#{alphabet[rand(26)].downcase}#{alphabet[rand(26)].downcase}" }
  let(:trades) { {old_namespace => donned_namespace} }
  let(:metadata) { {} }
  let(:verbose) { false }
  let(:instance) { described_class.new(**args) }

  describe "#initialize" do
    subject(:init) { instance }

    it "does not raise error" do
      block_is_expected.not_to raise_error
    end
  end

  describe "#required?" do
    subject(:required) { instance.required? }

    it "does not raise error" do
      block_is_expected.not_to raise_error
    end

    it "returns false" do
      expect(required).to be(false)
    end

    context "when doff and donned" do
      before { instance.doff_and_don }

      it "returns true" do
        expect(required).to be(true)
      end
    end
  end

  describe "#doff_and_don" do
    subject(:doff_and_don) { instance.doff_and_don }

    it "does not raise error" do
      block_is_expected.not_to raise_error
    end

    it "returns nil" do
      expect(doff_and_don).to be_nil
    end

    context "when verbose" do
      let(:verbose) { true }

      it "returns nil" do
        expect(doff_and_don).to be_nil
      end
    end

    context "with deeply nested directories, load order dependencies, and conditional files" do
      let(:gem_name) { "fake_inline_svg" }
      let(:old_namespace) { "FakeInlineSvg" }

      around do |example|
        Dir.mktmpdir do |fake_gem_root|
          @fake_gem_root = fake_gem_root
          lib_dir = File.join(fake_gem_root, "lib")
          FileUtils.mkdir_p(File.join(lib_dir, "fake_inline_svg", "action_view"))
          FileUtils.mkdir_p(File.join(lib_dir, "fake_inline_svg", "transform_pipeline", "transformations"))

          File.write(
            File.join(lib_dir, "fake_inline_svg.rb"),
            <<~RUBY
              require_relative "fake_inline_svg/action_view/helpers"
              require_relative "fake_inline_svg/transform_pipeline/transformations/transformation"
              require_relative "fake_inline_svg/transform_pipeline/transformations/aria_attributes"
              require_relative "fake_inline_svg/railtie" if defined?(NonExistentRailsConst)
            RUBY
          )
          File.write(
            File.join(lib_dir, "fake_inline_svg", "action_view", "helpers.rb"),
            <<~RUBY
              module FakeInlineSvg
                module ActionView
                  module Helpers
                    def self.ready?
                      true
                    end
                  end
                end
              end
            RUBY
          )
          File.write(
            File.join(lib_dir, "fake_inline_svg", "transform_pipeline", "transformations", "transformation.rb"),
            <<~RUBY
              module FakeInlineSvg
                module TransformPipeline
                  module Transformations
                    class Transformation; end
                  end
                end
              end
            RUBY
          )
          File.write(
            File.join(lib_dir, "fake_inline_svg", "transform_pipeline", "transformations", "aria_attributes.rb"),
            <<~RUBY
              module FakeInlineSvg
                module TransformPipeline
                  module Transformations
                    class AriaAttributes < Transformation; end
                  end
                end
              end
            RUBY
          )
          File.write(
            File.join(lib_dir, "fake_inline_svg", "railtie.rb"),
            <<~RUBY
              raise "railtie.rb must not be loaded when Rails is not defined"
            RUBY
          )

          example.run
        end
      end

      before do
        fake_spec = instance_double(Gem::Specification, full_gem_path: @fake_gem_root)
        allow(Gem).to receive(:loaded_specs).and_return({gem_name => fake_spec})
      end

      it "creates nested directories, respects entrypoint load order, and skips unrequired files" do
        expect { doff_and_don }.not_to raise_error
        expect(instance).to be_required
        klass = instance.as_klass
        expect(klass::ActionView::Helpers.ready?).to be(true)
        expect(klass::TransformPipeline::Transformations::AriaAttributes.superclass)
          .to eq(klass::TransformPipeline::Transformations::Transformation)
      end

      context "with an explicit entry_point" do
        let(:args) { super().merge(entry_point: "fake_inline_svg/action_view/helpers") }

        it "loads only the specified entry point" do
          expect { doff_and_don }.not_to raise_error
          expect(instance).to be_required
          expect(instance.as_klass::ActionView::Helpers.ready?).to be(true)
          expect(instance.as_klass.const_defined?(:TransformPipeline)).to be(false)
        end
      end

      context "with an explicit entry_point ending in .rb" do
        let(:args) { super().merge(entry_point: "fake_inline_svg/action_view/helpers.rb") }

        it "loads only the specified entry point" do
          expect { doff_and_don }.not_to raise_error
          expect(instance).to be_required
          expect(instance.as_klass::ActionView::Helpers.ready?).to be(true)
        end
      end

      context "with a block" do
        it "yields rewritten file contents before writing" do
          instance.doff_and_don { |content| content.gsub("true", ":from_block") }
          expect(instance.as_klass::ActionView::Helpers.ready?).to eq(:from_block)
        end
      end

      context "with a missing explicit entry_point" do
        let(:args) { super().merge(entry_point: "does_not_exist") }

        it "raises LoadError" do
          expect { doff_and_don }.to raise_error(LoadError, /Entry point not found: does_not_exist\.rb/)
        end
      end
    end

    context "without a matching entrypoint file" do
      let(:gem_name) { "alt_custom_gem" }
      let(:old_namespace) { "AltCustomRoot" }

      around do |example|
        Dir.mktmpdir do |fake_gem_root|
          @fake_gem_root = fake_gem_root
          lib_dir = File.join(fake_gem_root, "lib")
          FileUtils.mkdir_p(File.join(lib_dir, "alt_custom", "nested"))

          File.write(
            File.join(lib_dir, "alt_custom.rb"),
            <<~RUBY
              module AltCustomRoot
                class Base; end
              end
            RUBY
          )
          File.write(
            File.join(lib_dir, "alt_custom", "nested", "child.rb"),
            <<~RUBY
              module AltCustomRoot
                class Child < Base; end
              end
            RUBY
          )

          example.run
        end
      end

      before do
        fake_spec = instance_double(Gem::Specification, full_gem_path: @fake_gem_root)
        allow(Gem).to receive(:loaded_specs).and_return({gem_name => fake_spec})
      end

      it "falls back to loading files shallowest-first" do
        expect { doff_and_don }.not_to raise_error
        expect(instance).to be_required
        expect(instance.as_klass::Child.superclass).to eq(instance.as_klass::Base)
      end

      context "when verbose" do
        let(:verbose) { true }

        it "logs files without an entry point line" do
          expect { doff_and_don }.to output(/Donned files:/).to_stdout
          expect(instance).to be_required
        end
      end
    end

    context "when gem is not loaded" do
      let(:gem_name) { "nonexistent_unloaded_gem" }

      it "skips doff_and_don and returns nil from as_klass" do
        expect { doff_and_don }.to output(/Skipped \(not loaded/).to_stdout
        expect(instance.as_klass).to be_nil
      end
    end

    context "with a hyphenated gem name using a nested entrypoint" do
      let(:gem_name) { "fake-dashed" }
      let(:old_namespace) { "FakeDashed" }

      around do |example|
        Dir.mktmpdir do |fake_gem_root|
          @fake_gem_root = fake_gem_root
          lib_dir = File.join(fake_gem_root, "lib")
          FileUtils.mkdir_p(File.join(lib_dir, "fake", "dashed"))

          File.write(
            File.join(lib_dir, "fake", "dashed.rb"),
            <<~RUBY
              require_relative "dashed/core"
            RUBY
          )
          File.write(
            File.join(lib_dir, "fake", "dashed", "core.rb"),
            <<~RUBY
              module FakeDashed
                LOADED = true
              end
            RUBY
          )

          example.run
        end
      end

      before do
        fake_spec = instance_double(Gem::Specification, full_gem_path: @fake_gem_root)
        allow(Gem).to receive(:loaded_specs).and_return({gem_name => fake_spec})
      end

      it "resolves the nested hyphen-to-slash entrypoint" do
        expect { doff_and_don }.not_to raise_error
        expect(instance).to be_required
        expect(instance.as_klass::LOADED).to be(true)
      end
    end
  end

  describe "#doffed_primary_namespace" do
    subject(:doffed_primary_namespace) { instance.doffed_primary_namespace }

    it "does not raise error" do
      block_is_expected.not_to raise_error
    end

    it "returns first original namespace" do
      expect(doffed_primary_namespace).to eq(old_namespace)
    end

    context "when multiple namespaces" do
      let(:trades) do
        {
          "Blue" => "Green",
          old_namespace => donned_namespace
        }
      end

      it "returns first original namespace" do
        expect(doffed_primary_namespace).to eq("Blue")
      end
    end
  end

  describe "#donned_primary_namespace" do
    subject(:donned_primary_namespace) { instance.donned_primary_namespace }

    it "does not raise error" do
      block_is_expected.not_to raise_error
    end

    it "returns first new namespace" do
      expect(donned_primary_namespace).to eq(donned_namespace)
    end

    context "when multiple namespaces" do
      let(:trades) do
        {
          "Blue" => "Green",
          old_namespace => donned_namespace
        }
      end

      it "returns first new namespace" do
        expect(donned_primary_namespace).to eq("Green")
      end
    end
  end

  describe "#gem_path" do
    it "includes the gem's name" do
      expect(instance.gem_path).to include(gem_name)
    end
  end

  describe "#as_klass" do
    subject(:as_klass) { instance.as_klass }

    context "when not doffed and donned" do
      it "raises error" do
        block_is_expected.to raise_error(NameError, "uninitialized constant #{donned_namespace}")
      end
    end

    context "when doff and donned" do
      before { instance.doff_and_don }

      it "does not raise error" do
        block_is_expected.not_to raise_error
      end

      it "returns a module/class with name of new namespace" do
        expect(as_klass.name).to eq(donned_namespace)
      end
    end
  end
end
