# Lovevery fork of the Statsig Ruby SDK

This repository is the Lovevery fork of [statsig-io/ruby-sdk](https://github.com/statsig-io/ruby-sdk). It exists so our services can use `connection_pool` 3 and `http` 6 on Ruby 4. Upstream `statsig` 2.9.7 requires `connection_pool ~> 2.4` and `http < 6.0`, so Bundler cannot resolve it next to the versions our services lock.

## How it differs from upstream

- The gem keeps the name `statsig`. The first fork release has the same number as upstream 2.9.7, but the code is different, so treat the two as separate packages. After that, the version is chosen by hand when a release is created, so fork versions do not follow upstream's numbering.
- The gem version comes from the release tag and can be ahead of the `sdkVersion` the SDK reports. `sdkVersion` in `lib/statsig.rb` stays at the upstream base version (2.9.7 now), so it tells Statsig which upstream code the fork is based on.
- It requires Ruby 4.0 or later, which is the only version the fork's CI runs. Upstream declares 2.5.
- `connection_pool` is allowed from 2.5.4 up to (not including) 4.0, and `http` from 4.4 up to (not including) 7.0.
- It includes the `http` 6 fix (`res.headers` in `lib/spec_store.rb`), which is the change proposed upstream in [statsig-io/ruby-sdk#52](https://github.com/statsig-io/ruby-sdk/pull/52).
- The Statsig GitHub Actions workflows are removed. The tests run in `.github/workflows/test.yaml` on Ruby 4.0.10, and `.github/workflows/publish.yaml` publishes the gem.
- The gem is published to GitHub Packages at `https://rubygems.pkg.github.com/lovevery-digital`, not to rubygems.org.
- Development dependencies moved from the gemspec to the `Gemfile`.

## Installing it

Warning: install this gem only inside the `source "https://rubygems.pkg.github.com/lovevery-digital"` block. Gems outside that block come from rubygems.org, which has the upstream `statsig` under the same name. Bundler could then pick the wrong package.

```ruby
source "https://rubygems.pkg.github.com/lovevery-digital" do
  gem 'statsig', '2.9.7'
end
```

Declare `gem 'statsig'` explicitly inside that block, even when another gem needs it. Do not also install rubygems.org's `statsig`.

Bundler needs credentials for `rubygems.pkg.github.com/lovevery-digital`, because GitHub Packages requires a token even to install public packages. Use the same credentials as for the other Lovevery gems.

## Releasing

1. Merge the change to `main`.
2. Create a GitHub Release tagged `vX.Y.Z`, with `main` as the target.
3. The `Publish gem` workflow builds `statsig` X.Y.Z and pushes it to GitHub Packages.

You pick the version by hand; it does not follow upstream's numbering. The first fork release is v2.9.7.

To rehearse a release without pushing, run the `Publish gem` workflow manually from the Actions tab with a tag such as `v2.9.7` and `dry-run` checked. It builds and verifies the gem and stops before the push.

## Upstream base

The fork is based on statsig-io/ruby-sdk commit `52b4d5c4b5`, "[release] 2.9.7". Upstream publishes no `v2` tags, so the commit is the reference point.

## Rebasing onto a new upstream release

1. Add the upstream remote once: `git remote add --no-tags upstream https://github.com/statsig-io/ruby-sdk.git`
2. Fetch it without tags: `git fetch upstream --no-tags`. Never push upstream tags to this repository.
3. Rebase the fork's commits onto the new upstream release commit.
4. If upstream already contains the `res.headers['content-length']` change (statsig-io/ruby-sdk#52), drop or revert it here. Do not rely on the commit disappearing by itself, because a squash merge upstream changes its hash.
5. Set the gemspec fallback and `sdkVersion` to the new upstream base version together, in the same commit. `statsig.gemspec` holds the fallback and `lib/statsig.rb` holds `sdkVersion`. `test_version` compares them.
6. Update the expected test count in `.github/workflows/test.yaml`, which hardcodes `217 tests`.
7. Update the base commit in the "Upstream base" section above.
8. Land the rebased history with `git push --force-with-lease origin main`. This needs a branch-protection bypass if `main` is protected. It does not cut a release; follow "Releasing" for that.

## Retiring the fork

When an upstream release allows `connection_pool` 3 and `http` 6, switch the services back to the rubygems.org `statsig` gem and archive this repository.

# Statsig Ruby Server SDK

[![build-and-test](https://github.com/statsig-io/ruby-sdk/actions/workflows/build-and-test.yml/badge.svg?branch=main)](https://github.com/statsig-io/ruby-sdk/actions/workflows/build-and-test.yml)

The Statsig Ruby SDK for multi-user, server side environments. If you need a SDK for another language or single user client environment, check out our [other SDKs](https://docs.statsig.com/#sdks).

Statsig helps you move faster with Feature Gates (Feature Flags) and Dynamic Configs. It also allows you to run A/B tests to validate your new features and understand their impact on your KPIs. If you're new to Statsig, create an account at [statsig.com](https://www.statsig.com).

## Getting Started

Check out our [SDK docs](https://docs.statsig.com/server/rubySDK) to get started.

## Config download fallback URLs

Set `download_config_specs_fallback_urls` to an ordered list of full config-download endpoint bases. The SDK appends the server secret and `.json` to each base, tries each URL after the primary fails, and stops at the first valid config response. For example, to use the default CDN first and an explicitly configured alternative second:

```ruby
options = StatsigOptions.new(
  download_config_specs_fallback_urls: [
    'https://api.statsig.com/v2/download_config_specs/'
  ]
)
Statsig.initialize('secret-your-server-key', options)
```

The primary remains `download_config_specs_url` (the Statsig CDN by default). The fallback list also works when the primary is the default CDN. Duplicate URLs and URLs equal to the primary are skipped after trailing-slash normalization.

| `download_config_specs_fallback_urls` | Behavior |
| --- | --- |
| `nil` (default) | Preserve `fallback_to_statsig_api`: when true and the primary is a custom URL, fall back to the Statsig CDN. |
| `[]` | Disable fallback, even when `fallback_to_statsig_api` is true. |
| Non-empty list | Try the listed URLs in order after a primary failure, regardless of `fallback_to_statsig_api`. |

Fallbacks run during initialization after a failed primary request. During background sync, they run on every fifth failed primary poll. Each fallback gets one request and uses the configured `network_timeout`. Direct-origin use is opt-in; choose endpoints appropriate for your deployment's capacity and rate limits.

## Testing

Each server SDK is tested at multiple levels - from unit to integration and e2e tests. Our internal e2e test harness runs daily against each server SDK, while unit and integration tests can be seen in the respective github repos of each SDK. The `server_sdk_consistency_test` runs a validation test on local rule/condition evaluation for this SDK against the results in the statsig backend.
