-- Client-built Blender geometry. Keeps the existing authoritative collision chassis.
local AssetService = game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local Visual = {}
local template, building, failure
local meshes = {} -- EditableMesh content must remain alive while clones use it.

function Visual.Paint(model, color)
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") and part:GetAttribute("BodyPaint") then part.Color = color end
    end
end

function Visual.Create()
    while building do task.wait() end
    if failure then return nil, failure end
    if not template then
        building = true
        local candidate = Instance.new("Model")
        candidate.Name = "RR_Apex"
        local ok, err = pcall(function()
            local groups = HttpService:JSONDecode(require(script.Parent.ApexGeometry))
            for _, group in ipairs(groups) do
                local mesh = assert(AssetService:CreateEditableMesh(), "Mesh memory budget exhausted")
                table.insert(meshes, mesh)
                local vertices, positions, sums = {}, {}, {}
                for i, v in ipairs(group.vertices) do
                    positions[i] = Vector3.new(v[1], v[2], v[3])
                    vertices[i] = mesh:AddVertex(positions[i])
                    sums[i] = Vector3.zero
                end
                for _, t in ipairs(group.triangles) do
                    local n = (positions[t[2]]-positions[t[1]]):Cross(positions[t[3]]-positions[t[1]])
                    for _, i in ipairs(t) do sums[i] += n end
                end
                local normals = {}
                for i, n in ipairs(sums) do normals[i] = mesh:AddNormal(n.Magnitude > 0.00001 and n.Unit or Vector3.yAxis) end
                for _, t in ipairs(group.triangles) do
                    local face = mesh:AddTriangle(vertices[t[1]],vertices[t[2]],vertices[t[3]])
                    mesh:SetFaceNormals(face,{normals[t[1]],normals[t[2]],normals[t[3]]})
                end
                local fixed = assert(AssetService:CreateEditableMeshAsync(Content.fromObject(mesh), {FixedSize=true}), "Fixed mesh allocation failed")
                meshes[#meshes] = fixed
                mesh:Destroy()
                local part = AssetService:CreateMeshPartAsync(Content.fromObject(fixed))
                part.Name = group.name
                -- Mesh vertices use chassis-local coordinates; MeshPart origin is mesh origin.
                part.CFrame = CFrame.identity
                part.Anchored = true
                part.CanCollide = false; part.CanTouch = false; part.CanQuery = false
                part.Massless = true; part.DoubleSided = true
                local c = group.color
                local function srgb(x) return x <= 0.0031308 and x*12.92 or 1.055*x^(1/2.4)-0.055 end
                part.Color = Color3.new(srgb(c[1]),srgb(c[2]),srgb(c[3]))
                part.Material = Enum.Material.SmoothPlastic
                part.Reflectance = group.paint and 0.12 or 0
                if string.find(group.name,"LED") then part.Material = Enum.Material.Neon end
                part:SetAttribute("BodyPaint",group.paint)
                part:SetAttribute("WheelAssembly",group.wheel)
                part.Parent = candidate
                task.wait()
            end
        end)
        building = false
        if not ok then
            candidate:Destroy()
            for _, mesh in ipairs(meshes) do mesh:Destroy() end
            table.clear(meshes)
            failure = tostring(err)
            return nil, failure
        end
        template = candidate
    end
    return template:Clone()
end
return Visual
