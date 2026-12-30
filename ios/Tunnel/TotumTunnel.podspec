# Il componente per il «Fuori casa» (AD-106), costruito dal repo del daemon con
# `tool/build_tunnel_ios.sh`. Il Podfile lo prende soltanto se c'è.
Pod::Spec.new do |s|
  s.name = 'TotumTunnel'
  s.version = '0.1.0'
  s.summary = 'Porta il canale dei telefoni fuori casa'
  s.homepage = 'https://homun.app/totum'
  s.license = { :type => 'Proprietary' }
  s.author = 'Homun'
  s.source = { :path => '.' }
  s.platform = :ios, '15.0'
  s.vendored_frameworks = 'TotumTunnel.xcframework'
end
